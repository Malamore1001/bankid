

(function($){
	jQuery(document).ready(function($) {
		$('.sacoTco.responsive-dropdown a.button, .sacoTco.responsive-dropdown select').on('change', function() {
				 var url = $(this).parent().parent().parent().attr('data-selected-value');
				 if(url != ''){
					if(url == url) {
						window.location = url;
					}
					return false;
				}
		});
	});
})(jQuery)