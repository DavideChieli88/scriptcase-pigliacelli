/**
 * UAT form_documenti → pulsante PHP "Invia per correzione"
 * Incollare tutto il corpo su btn_invia_correzione.
 * Nome pulsante: btn_invia_correzione
 *
 * IDE: Programming → Buttons → btn_invia_correzione → tipo PHP
 * (non JavaScript). Incolla questo corpo. Poi genera.
 *
 * Mette il flag in sessione e lancia il salvataggio. onValidate e
 * onAfterUpdate leggono $_SESSION['doc_invia_correzione'].
 */

$_SESSION['doc_invia_correzione'] = '1';
sc_ajax_javascript('nm_atualiza', array('alterar'));
