/*
 * KB Call Recorder: an unofficial fork of ShizuCallRecorder, maintained by kodbuzz.
 *  Based on ShizuCallRecorder, Copyright (C) 2026-present kitsumed (Med)
 *  This software is licensed under the GNU General Public License v3 or later, with additional terms as permitted under Section 7.
 *  The full license text is available in the LICENSE file at the root of this project.
 *  This software is distributed WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
 */

package com.kitsumed.shizucallrecorder.ui.common

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.kitsumed.shizucallrecorder.R
import com.kitsumed.shizucallrecorder.system.openGithub
import com.kitsumed.shizucallrecorder.system.openKbForkRepository

/**
 * kodbuzz fork: notice that this app is an unofficial fork, with the attribution and link
 * to the original project required by the upstream license (GPLv3 Section 7 additional terms).
 *
 * @param showButtons Whether to show buttons opening the original project and the fork source.
 */
@Composable
fun KbForkNotice(modifier: Modifier = Modifier, showButtons: Boolean = true) {
    val context = LocalContext.current
    Card(
        modifier = modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.tertiaryContainer,
            contentColor = MaterialTheme.colorScheme.onTertiaryContainer
        )
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Text(
                text = stringResource(R.string.kb_fork_notice_title),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )
            Text(
                text = stringResource(R.string.kb_fork_notice),
                style = MaterialTheme.typography.bodyMedium
            )
            Text(
                text = stringResource(R.string.kb_fork_attribution),
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.SemiBold
            )
            if (showButtons) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(
                        onClick = { context.openGithub() },
                        modifier = Modifier.weight(1f)
                    ) { Text(stringResource(R.string.kb_fork_open_original)) }
                    OutlinedButton(
                        onClick = { context.openKbForkRepository() },
                        modifier = Modifier.weight(1f)
                    ) { Text(stringResource(R.string.kb_fork_open_fork)) }
                }
            }
        }
    }
}
