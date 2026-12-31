#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("acknowledgements","funding","ai-declaration","ai-methods","consent-participate","conflicts","ethics","data-availability"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let named=not meta.is_blind
  let mode=g("document_part",d:"manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  let sans=latin-serif
  let light=latin-serif
  set heading(numbering:none)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(font:light,size:12pt,weight:"regular")
  show heading.where(level:3):set text(font:light,size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(font:light,size:12pt,weight:"regular",style:"italic")
  show quote.where(block:true):set block(above:10pt,below:10pt)
  show quote.where(block:true):set quote(quotes:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(center)
  show figure.caption:set text(size:12pt)
  show figure.where(kind:table):it=>{show figure.caption:set text(size:12pt);it}
  set table(stroke:.5pt,inset:3pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("arethusa-note").step()
    context{let n=counter("arethusa-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<arethusa-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let notes()=context{
    let entries=query(selector(<arethusa-note>).before(here()))
    if entries.len()>0{heading(numbering:none)[Notes];for m in entries{block(width:100%,above:15.6pt,below:15.6pt,[#m.value.n. #m.value.body])}}
  }
  let title()=if has(meta.title){block(above:0pt,below:15.6pt,width:100%,sticky:true,align(center,strong(meta.title)))}
  let head(t)=heading(numbering:none,t)
  let section(t,k)=if available(k){head(t);s(k);parbreak()}
  let title-page()={
    title()
    if named {
      set par(first-line-indent:0pt)
      for a in people{
        let affiliation=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).join("; ")
        block(width:100%,[#strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author) ]}])
        for v in (a.at("position",default:""),affiliation,a.at("department",default:""),a.at("address",default:""),a.at("location",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(has){block(v)}
      }
      section("Author note","author-note");section("Contact details","contact-details")
    }
  }
  if mode=="title"{title-page();return}
  if named{title-page()}else{title()}
  if available("abstract"){section("Abstract","abstract")}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  s("body");s("tables");s("figures")
  section("Acknowledgments","acknowledgements");section("Funding","funding")
  section("AI use","ai-declaration");section("AI use in methods","ai-methods")
  section("Informed consent","consent-participate");section("Conflict of interest","conflicts")
  section("Ethics","ethics");section("Data availability","data-availability");if named{section("Author contributions","author-contributions")}
  section("Appendix","appendix");section("Figure captions","figure-legends");section("Image credits","image-credits");section("Supplementary material","supplement");section("Source code","code")
  section("Translation credit","translation-credit");section("Permissions","permissions")
  notes()
  if available("bibliography") or available("bib_manual"){
    head([Bibliography])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }

}
