#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("funding","language-consultants","ai-declaration","ai-methods","ethics","consent-participate","data-availability","conflicts"){k+"-blind"}else{k},default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:2.2pt,first-line-indent:(amount:1em,all:false),justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt,sticky:true)
  set enum(numbering:"(1)",indent:1em)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:8pt,sticky:true,strong(meta.title))}
  let author-details()=if named{
    for a in authors{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
      for x in ("address","present_address","email","phone","orcid","location"){if has(a.at(x,default:"")){block(a.at(x))}}
    }
  }
  show footnote.entry:e=>if mode=="complete"{e}
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode!="complete"
  let refs()=if available("bibliography") or available("bib_manual"){
    head([References]);if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:2.2pt,entry-spacing:2.2pt,hanging-indent:1em)}else{s("bib_manual")}
  }
  if mode=="title"{title();author-details();if named{sect("Author note","author-note")};return}
  title();author-details()
  if mode=="complete"{sect("Abstract","abstract");if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}}
  // Official submission prohibits footnotes; keep user notes as ordinary parenthetical content instead.
  {
    show footnote:f=>if mode=="complete"{f}else{[ (#f.body)]}
    s("body");s("tables");s("figures");sect("Appendix","appendix")
    sect("AI use in research methods","ai-methods");sect("Ethics statement","ethics");sect("Informed consent","consent-participate");sect("Data availability","data-availability");sect("AI use disclosure","ai-declaration");sect("Conflicts of interest","conflicts")
    refs()
    if available("funding"){block(s("funding"))}
    if available("language-consultants"){block(s("language-consultants"))}
    sect("Additional figure captions","figure-legends");sect("Image credits","image-credits")
    if mode=="complete"{if named{sect("Acknowledgments","acknowledgements");sect("Author note","author-note");sect("Author contributions","author-contributions")};sect("Supplementary material","supplement");sect("Source code","code")}
  }
}
