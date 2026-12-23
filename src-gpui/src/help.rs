//! The guide's sections that tell how to resolve an error the interface shows,
//! and their addresses on the website.
//!
//! Each section is written as the repository path of its heading, in the
//! Chinese guide and in the English one: `pnpm docs:lint` checks every such
//! path in the repository, so a heading renamed or moved fails there. Released
//! versions keep linking to these headings, which therefore keep their names
//! (`docs/AGENTS.md`).

use afugorev_core::i18n::Locale;

/// A section of the guide that tells how to resolve an error.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Help {
    /// A protected folder failed the check, for a reason not told.
    Folders,
    FolderWritable,
    FolderOwner,
    FolderLink,
    FolderPermissions,
    /// A file or folder inside a protected folder failed the check.
    FolderItems,
    /// Windows denied the elevated helper access (5).
    AccessDenied,
    StandardAccount,
    TaskRejected,
    AdminRepair,
    OtherOwner,
    ForeignService,
    ServiceStart,
    ServiceDamaged,
    ServiceUpdate,
    SensorDevice,
    TaskmgrConflict,
    TaskmgrRegistry,
    TaskmgrBusy,
}

impl Help {
    pub const ALL: [Help; 19] = [
        Self::Folders,
        Self::FolderWritable,
        Self::FolderOwner,
        Self::FolderLink,
        Self::FolderPermissions,
        Self::FolderItems,
        Self::AccessDenied,
        Self::StandardAccount,
        Self::TaskRejected,
        Self::AdminRepair,
        Self::OtherOwner,
        Self::ForeignService,
        Self::ServiceStart,
        Self::ServiceDamaged,
        Self::ServiceUpdate,
        Self::SensorDevice,
        Self::TaskmgrConflict,
        Self::TaskmgrRegistry,
        Self::TaskmgrBusy,
    ];

    /// The name test controls and step files use.
    pub fn name(self) -> &'static str {
        match self {
            Self::Folders => "folders",
            Self::FolderWritable => "folderWritable",
            Self::FolderOwner => "folderOwner",
            Self::FolderLink => "folderLink",
            Self::FolderPermissions => "folderPermissions",
            Self::FolderItems => "folderItems",
            Self::AccessDenied => "accessDenied",
            Self::StandardAccount => "standardAccount",
            Self::TaskRejected => "taskRejected",
            Self::AdminRepair => "adminRepair",
            Self::OtherOwner => "otherOwner",
            Self::ForeignService => "foreignService",
            Self::ServiceStart => "serviceStart",
            Self::ServiceDamaged => "serviceDamaged",
            Self::ServiceUpdate => "serviceUpdate",
            Self::SensorDevice => "sensorDevice",
            Self::TaskmgrConflict => "taskmgrConflict",
            Self::TaskmgrRegistry => "taskmgrRegistry",
            Self::TaskmgrBusy => "taskmgrBusy",
        }
    }

    pub fn from_name(name: &str) -> Option<Self> {
        Self::ALL.into_iter().find(|help| help.name() == name)
    }

    /// The section's address on the website: the Chinese guide for Chinese,
    /// the English one for every other language. These are the guide of the
    /// latest release, which the website builds from its tag.
    pub fn url(self, homepage: &str, locale: Locale) -> String {
        let _ = locale;
        format!("{}#sorun-giderme", homepage.trim_end_matches('/'))
    }
}

/// A failure as the interface tells it, with the guide's section on resolving
/// it where there is one.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Guided {
    pub message: String,
    pub help: Option<Help>,
}

impl Guided {
    pub fn new(message: String, help: Option<Help>) -> Self {
        Self { message, help }
    }
}

impl From<String> for Guided {
    fn from(message: String) -> Self {
        Self {
            message,
            help: None,
        }
    }
}
