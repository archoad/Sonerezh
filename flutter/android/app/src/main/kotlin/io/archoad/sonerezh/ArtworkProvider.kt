package io.archoad.sonerezh

import android.content.ContentProvider
import android.content.ContentValues
import android.database.Cursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import java.io.File
import java.io.FileNotFoundException

/**
 * Sert en lecture seule les pochettes écrites par l'appli dans
 * `cache/artwork/`, pour Android Auto et le système (écran « En cours de
 * lecture », listes d'albums), qui n'ont pas accès aux fichiers privés.
 * Seuls les noms produits par l'appli (`<8 chiffres hexadécimaux>.img`)
 * sont acceptés : aucun autre fichier n'est atteignable.
 */
class ArtworkProvider : ContentProvider() {
    private val name = Regex("^[0-9a-f]{8}\\.img$")

    override fun onCreate() = true

    override fun getType(uri: Uri) = "image/jpeg"

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") throw SecurityException("Lecture seule")
        val segment = uri.lastPathSegment
        if (uri.pathSegments.size != 1 || segment == null || !name.matches(segment)) {
            throw FileNotFoundException(uri.toString())
        }
        val file = File(File(context!!.cacheDir, "artwork"), segment)
        if (!file.isFile) throw FileNotFoundException(uri.toString())
        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? = null

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?) = 0

    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ) = 0
}
