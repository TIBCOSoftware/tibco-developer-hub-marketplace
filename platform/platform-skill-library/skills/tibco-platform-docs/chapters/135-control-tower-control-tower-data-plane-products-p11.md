# Control Tower: Control Tower Data Plane: Products (Part 11)

## Organizing Applications with Folders and Revisions

TIBCO BusinessWorks™ 5 (On-premise) organizes deployed applications into an
Application Management folder tree that is held by the Hawk agent on each machine, and it
retains a deployment revision history for each application. Use the following Control Tower
CI/CD APIs to inspect the folder tree, create, edit, and delete folders, move applications
and folders between them, and revert or truncate application revisions. 

Note: All paths in this chapter are relative to the /cp/bw5 base path of the Control Tower BW5 On-premise API. 

## API for Viewing the Application Folder Tree 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/folders API
to retrieve the Application Management folder tree for a machine. 

Omit sourceFolderPath to retrieve the whole tree, or set it
to anchor the result at a single folder. 

A sourceFolderPath that does not exist returns 404 rather
than an empty result. 

This operation answers which folders exist; to find out whether an application exists
or which folder it is in, list applications with GET /v1/ct/{dataPlaneId}/applications , optionally narrowed by
its folderPath query parameter. 

Note: The appNameFilter parameter of GET /v1/ct/{dataPlaneId}/applications is a substring match. It
narrows a listing, but it is not by itself an exact existence check for an
application. 

To retrieve the application folder tree, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name whose folder tree is returned. This can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

sourceFolderPath String query No The folder to anchor the tree at, relative to the Application Management
root, for example Divya or sampada/test ; omit it or pass / for the whole tree. 

## API for Moving Applications Between Folders 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/move API to
move the named applications from a source folder path to a destination folder path. 

The data plane identifier and the domain name are taken from the path, so they are not
repeated in the request body. 

Give sourceFolderPath and destinationFolderPath relative to the Application Management
root, where / is the root itself, for example a move from / to /archived ; the available folders
can be obtained using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/folders . 

To move a folder rather than a set of applications, use POST /v1/ct/{dataPlaneId}/domains/{domain}/folders/move . 

To move applications between folders, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body No The machine (Hawk agent) name that holds the applications. This can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

appNames Array body No The names of the applications to move. 

sourceFolderPath String body No The folder path that the applications are moved from. 

destinationFolderPath String body No The folder path that the applications are moved to. 

## API for Reverting Application Revisions 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/revisions/revert API to revert an application to a previously deployed revision or, when preview is set to true , list the
revisions that the application can be reverted to. 

Identify the application with appName , and to perform the
revert also supply selectedRevision using a revisionNumber returned by a call made with preview=true . 

A call made with preview=true is non-mutating and does not
require selectedRevision , which is ignored for a preview. 

The machineName is resolved server-side from the domain when
it is omitted. 

A call made without preview=true changes the deployed application. Obtain the revisionNumber from a preview call and confirm it before you
perform the revert. 

To revert an application to an earlier revision, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

preview Boolean query No When set to true , returns the revisions that the
application can be reverted to instead of performing the revert. 

appName String body Yes The application name, from which the domain-prefixed deployment name is
derived server-side. 

selectedRevision String body No The deployment revision to revert to, taken from the revisionNumber of a call made with preview=true ; it is required to perform the revert
and is ignored for a preview. 

machineName String body No The machine (Hawk agent) name, which is resolved server-side from the
domain when omitted. 

## API for Truncating Application Revisions 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/revisions/truncate API to truncate the stored deployment revisions of the listed applications and free the
revision history. 

The outcome is reported for each application separately, so the call can partially
succeed. 

A CI/CD pipeline must therefore inspect the per-application outcome rather than rely
on the overall status of the call. 

Truncation discards the stored deployment
revision history of the listed applications. Review the revertable revisions with POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/revisions/revert?preview=true before you truncate. 

To truncate stored application revisions, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

apps Array body No The applications whose revisions are truncated, where each entry supplies a machineName and an appName . 

## API for Deleting Folders 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/folders API to delete one
or more folders from the Application Management tree. 

This operation takes no request body: the machine and the folder names are both supplied
as query parameters. 

Comma-separate the folder names to delete more than one folder in a single call. 

This operation removes folders from the
Application Management tree, and because name accepts a
comma-separated list, a single call can delete several folders. Confirm what the folders
hold with GET /v1/ct/{dataPlaneId}/domains/{domain}/folders/hierarchy before you call this API. 

To delete folders, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name for the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

name String query Yes The folder name or names to delete, relative to the Application Management
root, for example MyFolder or Parent/Child , comma-separated for multiple
folders. 

## API for Creating a Folder 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/folders API to create a
folder in the BW5 Application Management tree. 

Set name to the folder's own name, without slashes, and use parentFolderPath to select where the folder is created. 

Omit parentFolderPath to create a top-level folder, or pass
a path such as Application Management/Parent to nest the new
folder under an existing folder. 

To create a folder, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name for the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

name String body Yes The new folder's own name, which must not contain slashes. 

parentFolderPath String body No The parent folder path to create the folder under, for example Application Management . Defaults to the Application
Management root. 

description String body No The folder description. 

contact String body No The folder contact. 

## API for Editing a Folder 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/folders API to rename a
folder or update its description and contact. 

Identify the existing folder with name , and supply newName , newDescription , or newContact for the values you want to change. 

Existing folder names can be obtained using GET /v1/ct/{dataPlaneId}/domains/{domain}/folders/hierarchy . 

To edit a folder, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name for the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

name String body Yes The existing folder name. 

newName String body No The new folder name. 

newDescription String body No The new folder description. 

newContact String body No The new folder contact. 

## API for Viewing Folder Details 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/folders/details API to
retrieve the description and contact details of a single folder. 

The folder is identified by its own name, for example MyFolder , and not by a path. 

Folder names can be obtained using GET /v1/ct/{dataPlaneId}/domains/{domain}/folders/hierarchy . 

To view the details of a folder, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name for the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

name String query Yes The folder's own name, for example MyFolder , and not a folder path. 

## API for Viewing the Folder Hierarchy 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/folders/hierarchy API to
retrieve the full folder and application hierarchy tree for a BW5 Hawk domain agent. 

Navigate the returned tree to locate a specific folder before you edit, move, or delete
it. 

Use parentFolderPath to anchor the tree at a folder other
than the Application Management root. 

To retrieve the folder hierarchy, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name for the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

parentFolderPath String query No The root folder path to anchor the tree at. Defaults to the Application
Management root. 

## API for Moving a Folder 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/folders/move API to move
one or more applications or folders from a source folder path to a destination folder
path. 

Both sourceFolderPath and destinationFolderPath are required, and each is given as a full
folder path, for example Application Management/A and Application Management/B . 

Supply appNames to move the named applications, or leave it
empty to move the source folder itself. 

The available paths can be obtained using GET /v1/ct/{dataPlaneId}/domains/{domain}/folders/hierarchy . 

To move a folder, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane, from which the data-plane credential is resolved server-side
together with your Bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name for the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

appNames Array body No The names of the applications to move. 

sourceFolderPath String body Yes The source folder path that the applications or folders are moved
from. 

destinationFolderPath String body Yes The destination folder path that the applications or folders are moved
to.
