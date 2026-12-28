import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_template/features/roles/domain/experience.dart';
import 'package:flutter_template/features/roles/domain/tax_id.dart';
import 'package:flutter_template/shared/photos/photo_picker.dart';

/// The roles that apply from the phone. The investor still applies on the
/// web. Gear, Talent and Performer Foxer were folded into Provider and take
/// no new applications.
const appliesInApp = <String>{
  'providerFoxer',
  'venueFoxer',
  'eventFoxer',
  'eventCoordinator',
};

/// The documents an application asks for. [field] is the name the API reads
/// the file under. A Foxer gives the first five; an Organizer gives a valid
/// ID, a background clearance and a selfie.
enum KycDocument {
  validId('validId1'),
  nbi('nbiFile'),
  tinId('tinIdFile'),
  birPermit('birPermitFile'),
  selfie('selfieFile'),
  backgroundClearance('backgroundClearanceFile');

  const KycDocument(this.field);

  final String field;
}

/// The name the API reads a portfolio or resume under, in an application and
/// in a resubmission. A PDF or Word document only (app#371).
const portfolioFileField = 'portfolioFile';

/// How many portfolio links an application may give, and how long each may
/// be. The API checks the same.
const maxPortfolioLinks = 5;
const _maxPortfolioLinkLength = 2048;

/// What is wrong with the portfolio links field.
sealed class PortfolioLinksProblem extends Equatable {
  const PortfolioLinksProblem();
}

/// This link isn't a full http(s) web address.
class PortfolioLinkInvalid extends PortfolioLinksProblem {
  const PortfolioLinkInvalid(this.link);

  final String link;

  @override
  List<Object?> get props => [link];
}

/// More than [maxPortfolioLinks].
class PortfolioLinksTooMany extends PortfolioLinksProblem {
  const PortfolioLinksTooMany();

  @override
  List<Object?> get props => [];
}

/// What a person fills in to apply as a Talent, Performer, Gear, Venue or
/// Event Foxer, or as an Organizer.
class RoleApplicationDraft extends Equatable {
  const RoleApplicationDraft({
    required this.roleType,
    this.businessName = '',
    this.contactNumber = '',
    this.phoneCode = '',
    this.address = '',
    this.description = '',
    this.bio = '',
    this.country = '',
    this.state = '',
    this.city = '',
    this.portfolioFile,
    this.types = '',
    this.portfolio = '',
    this.experience = '',
    this.claimingExperience = false,
    this.nbiNumber = '',
    this.tinNumber = '',
    this.tinCountry = '',
    this.taxIdIssued = true,
    this.specializations = const [],
    this.documents = const {},
  });

  final String roleType;

  /// Gear and venue.
  final String businessName;

  /// Venue only: how to reach them, where the venues are, and a few words
  /// about them (optional).
  final String contactNumber;

  /// Venue only: the calling code of the application's country, e.g. "63".
  /// [contactNumber] is sent with it (mobile#537).
  final String phoneCode;
  final String address;
  final String description;

  /// Event only: their background, and the base location they work from.
  final String bio;
  final String country;
  final String state;
  final String city;

  /// Event only, optional: a portfolio or resume, a PDF or Word document
  /// (app#371) picked with the document picker.
  final PickedPhoto? portfolioFile;

  /// What they offer, as the person typed it, separated by commas: the kinds
  /// of service, performance or gear.
  final String types;

  /// Links to their work, separated by commas: Provider and Event Foxer.
  final String portfolio;

  /// Years, as typed. Not for gear.
  final String experience;

  /// "I have more than 30 years of experience" (mobile#535): [experience]
  /// may go up to 50, with a PDF CV as [portfolioFile].
  final bool claimingExperience;
  final String nbiNumber;
  final String tinNumber;

  /// The 2-letter country [tinNumber] is from (mobile#529). The API checks
  /// the number against that country's formats; left out, it checks it as
  /// Philippine.
  final String tinCountry;

  /// Up to three, picked from the role's categories.
  final List<String> specializations;
  final Map<KycDocument, PickedPhoto> documents;

  bool get isProvider => roleType == 'providerFoxer';
  bool get isVenue => roleType == 'venueFoxer';
  bool get isEvent => roleType == 'eventFoxer';
  bool get isOrganizer => roleType == 'eventCoordinator';

  /// False when [tinCountry] issues no tax number (the API's `issuesTin`),
  /// so the tax document can't be required (mobile#529).
  final bool taxIdIssued;

  /// The documents the application asks for, in order.
  List<KycDocument> get askedDocuments => isOrganizer
      ? const [
          KycDocument.validId,
          KycDocument.backgroundClearance,
          KycDocument.selfie,
        ]
      : const [
          KycDocument.validId,
          KycDocument.nbi,
          KycDocument.tinId,
          KycDocument.birPermit,
          KycDocument.selfie,
        ];

  /// The ones it can't be sent without. A business registration is optional,
  /// since many countries let people work without one, and so is the tax
  /// document where the country issues no tax number (mobile#529). The API
  /// requires only an Organizer's.
  List<KycDocument> get requiredDocuments => [
        for (final doc in askedDocuments)
          if (doc != KycDocument.birPermit &&
              (doc != KycDocument.tinId || taxIdIssued))
            doc,
      ];

  /// "City, State, Country", as the web sends it, leaving out what is blank.
  String get location => [
        city,
        state,
        country,
      ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(', ');

  /// How many specializations a role may pick. A Provider has no limit (it
  /// must pick at least one); the other roles keep to three.
  static const maxSpecializations = 3;

  static int? maxSpecializationsFor(String roleType) =>
      roleType == 'providerFoxer' ? null : maxSpecializations;

  static List<String> split(String value) => [
        for (final s in value.split(','))
          if (s.trim().isNotEmpty) s.trim(),
      ];

  /// The portfolio links, without repeats.
  List<String> get portfolioLinks => split(portfolio).toSet().toList();

  /// What is wrong with the portfolio links, or null. Same rules as the API:
  /// full http(s) addresses with a real host, at most [maxPortfolioLinks].
  PortfolioLinksProblem? get portfolioProblem {
    final links = portfolioLinks;
    for (final link in links) {
      if (!_isWebAddress(link)) return PortfolioLinkInvalid(link);
    }
    if (links.length > maxPortfolioLinks) return const PortfolioLinksTooMany();
    return null;
  }

  static bool _isWebAddress(String link) {
    if (link.length > _maxPortfolioLinkLength) return false;
    final uri = Uri.tryParse(link);
    if (uri == null || !uri.hasAuthority) return false;
    if (uri.scheme != 'https' && uri.scheme != 'http') return false;
    if (uri.userInfo.isNotEmpty) return false;
    final host = uri.host;
    return host.contains('.') && !host.endsWith('.');
  }

  /// Digits only, and no more of them than the API takes.
  static String digits(String value, int max) {
    final d = value.replaceAll(RegExp(r'\D'), '');
    return d.length > max ? d.substring(0, max) : d;
  }

  /// Whole years up to 30, or 50 when claiming more (mobile#535).
  int? get years =>
      wholeYears(experience, yearsMax(claiming: claimingExperience));

  /// What stops a claim of more than 30 years. Its CV is [portfolioFile].
  ExperienceClaimProblem? get experienceProblem => experienceClaimProblem(
        experience: experience,
        claiming: claimingExperience,
        cv: portfolioFile,
      );

  /// What the API asks for before it takes the application. It also wants the
  /// documents, as the web does.
  bool get isComplete =>
      (isOrganizer
          ? bio.trim().isNotEmpty &&
              city.trim().isNotEmpty &&
              country.trim().isNotEmpty &&
              years != null
          : isEvent
              ? bio.trim().isNotEmpty &&
                  city.trim().isNotEmpty &&
                  country.trim().isNotEmpty
              : isVenue
                  ? businessName.trim().isNotEmpty &&
                      contactNumber.trim().isNotEmpty &&
                      address.trim().isNotEmpty &&
                      tinNumber.trim().isNotEmpty
                  : businessName.trim().isNotEmpty &&
                      split(types).isNotEmpty &&
                      specializations.isNotEmpty) &&
      portfolioProblem == null &&
      experienceProblem == null &&
      requiredDocuments.every(documents.containsKey);

  RoleApplicationDraft copyWith({
    String? businessName,
    String? contactNumber,
    String? phoneCode,
    String? address,
    String? description,
    String? bio,
    String? country,
    String? state,
    String? city,
    PickedPhoto? portfolioFile,
    bool clearPortfolioFile = false,
    String? types,
    String? portfolio,
    String? experience,
    bool? claimingExperience,
    String? nbiNumber,
    String? tinNumber,
    String? tinCountry,
    bool? taxIdIssued,
    List<String>? specializations,
    Map<KycDocument, PickedPhoto>? documents,
  }) =>
      RoleApplicationDraft(
        roleType: roleType,
        businessName: businessName ?? this.businessName,
        contactNumber: contactNumber ?? this.contactNumber,
        phoneCode: phoneCode ?? this.phoneCode,
        address: address ?? this.address,
        description: description ?? this.description,
        bio: bio ?? this.bio,
        country: country ?? this.country,
        state: state ?? this.state,
        city: city ?? this.city,
        portfolioFile:
            clearPortfolioFile ? null : portfolioFile ?? this.portfolioFile,
        types: types ?? this.types,
        portfolio: portfolio ?? this.portfolio,
        experience: experience ?? this.experience,
        claimingExperience: claimingExperience ?? this.claimingExperience,
        nbiNumber: nbiNumber ?? this.nbiNumber,
        tinNumber: tinNumber ?? this.tinNumber,
        tinCountry: tinCountry ?? this.tinCountry,
        taxIdIssued: taxIdIssued ?? this.taxIdIssued,
        specializations: specializations ?? this.specializations,
        documents: documents ?? this.documents,
      );

  /// The JSON the API reads from the `data` field, the way the web sends it.
  Map<String, dynamic> toData() => {
        if (isVenue) ...{
          'businessName': businessName.trim(),
          'contactNumber': internationalPhone(contactNumber, phoneCode),
          'address': address.trim(),
          if (description.trim().isNotEmpty) 'description': description.trim(),
        } else if (isOrganizer) ...{
          'bio': bio.trim(),
          'location': location,
          'experience': years,
        } else if (isEvent) ...{
          'bio': bio.trim(),
          'location': location,
          if (years != null) 'experience': years,
          if (portfolioLinks.isNotEmpty) 'portfolioUrls': portfolioLinks,
        } else if (isProvider) ...{
          'businessName': businessName.trim(),
          'assetTypes': split(types),
          'serviceTypes': split(types),
          if (years != null) 'experience': years,
          if (nbiNumber.isNotEmpty) 'nbiClearanceIdNumber': nbiNumber,
          if (portfolioLinks.isNotEmpty) 'portfolioUrls': portfolioLinks,
        },
        if (tinNumber.trim().isNotEmpty) ...{
          'tinNumber': tinNumber.trim(),
          if (tinCountry.isNotEmpty) 'tinCountry': tinCountry,
        },
        'specializations': specializations,
      };

  /// The whole application as the API takes it: the role, the data, and each
  /// document as a file.
  FormData toForm() => FormData.fromMap({
        'roleType': roleType,
        'data': jsonEncode(toData()),
        for (final e in documents.entries)
          e.key.field: MultipartFile.fromBytes(
            e.value.bytes,
            filename: e.value.name,
          ),
        if (portfolioFile != null)
          portfolioFileField: MultipartFile.fromBytes(
            portfolioFile!.bytes,
            filename: portfolioFile!.name,
          ),
      });

  @override
  List<Object?> get props => [
        roleType,
        businessName,
        contactNumber,
        phoneCode,
        address,
        description,
        bio,
        country,
        state,
        city,
        portfolioFile?.name,
        types,
        portfolio,
        experience,
        claimingExperience,
        nbiNumber,
        tinNumber,
        tinCountry,
        taxIdIssued,
        specializations,
        documents.keys.toList(),
      ];
}

/// The categories a role can declare as specializations, as the API names
/// them, in the web's order.
List<String> specializationOptions(String roleType) => switch (roleType) {
      // What an Organizer has helped run: event kinds, then venue kinds.
      'eventCoordinator' => const [
          'wedding',
          'birthday',
          'corporate',
          'social',
          'indoor',
          'outdoor',
          'hotel',
          'beach_resort',
          'garden',
        ],
      'eventFoxer' => const [
          'corporate',
          'birthday',
          'wedding',
          'social',
          'other',
        ],
      'venueFoxer' => const [
          'indoor',
          'outdoor',
          'hotel',
          'beach_resort',
          'garden',
          'mix',
          'other',
        ],
      'providerFoxer' => const [
          'furnitures',
          'sound_system',
          'decorations',
          'photography',
          'videography',
          'dj',
          'live_band',
          'mc',
          'design',
          'catering',
          'service_staff',
          'other',
        ],
      _ => const ['design', 'catering', 'service_staff', 'other'],
    };
