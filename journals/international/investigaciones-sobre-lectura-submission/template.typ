#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let authors=if named{meta.authors}else{()}
  let es=meta.lang_code.starts-with("es")
  let tr(a,b)=if es{b}else{a}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right,header-ascent:.5in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show ref:it=>if it.element!=none and it.element.func()==heading{link(it.target,it.element.body)}else{it}
  let inline=mode!="complete"
  show footnote:f=>if inline{[#h(.2em) (#f.body)]}else{f}
  set footnote.entry(separator:none) if inline
  show footnote.entry:e=>if not inline{e}
  show: oni-figures
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>context{
    if c.kind in (image,table){block(width:100%,sticky:true,align(left,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()}
      emph(c.body)
    }))}else{c}
  }
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k,required:false)=if available(k) or required{heading(numbering:none,t);if available(k){s(k)};parbreak()}
  let head()={
    title()
    if named{
      for a in authors{
        block(strong(a.name))
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{block(units.join("; "))}
        for (lab,v) in (("ORCID",a.at("orcid",default:"")),(tr("Email","Correo electrónico"),a.at("email",default:"")),(tr("Present address","Dirección actual"),a.at("present_address",default:"")),(tr("Address","Dirección"),a.at("address",default:"")),(tr("Telephone","Teléfono"),a.at("phone",default:"")),(tr("Author note","Nota de autoría"),a.at("note",default:""))){if has(v){block([#lab: #v])}}
        if a.at("corresponding",default:false){block(tr("Corresponding author","Autoría de correspondencia"))}
      }
      sect(tr("Author note","Nota de autoría"),"author-note")
      sect(tr("CRediT author contributions","Contribuciones de autoría CRediT"),"author-contributions",required:true)
      sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")
      sect(tr("Funding","Financiación"),"funding")
      sect(tr("Conflicts of interest","Conflictos de interés"),"conflicts")
    }
  }
  let abs()={
    if available("abstract"){heading(numbering:none,tr("Abstract","Resumen"));{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[ #emph[#tr("Keywords","Palabras clave"):] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let decl(t,k)=if named{sect(t,k)}else{sect(t,k+"-blind")}
  if mode=="title"{head()}
  else if mode=="cover"{if named{head();sect(tr("Cover letter","Carta de presentación"),"cover-letter")}}
  else if mode=="supplement"{title();sect(tr("Supplementary material","Material suplementario"),"supplement");if available("supplement"){refs()}}
  else{
    if named{head();pagebreak(weak:true)}else{title()}
    if named{title()}
    abs()
    if available("body"){oni-run-in-headings(s("body"),levels:(4,5))}
    sect(tr("Tables","Tablas"),"tables")
    sect(tr("Figures","Figuras"),"figures")
    decl(tr("Ethical considerations","Consideraciones éticas"),"ethics")
    decl(tr("Data availability","Disponibilidad de datos"),"data-availability")
    decl(tr("AI disclosure","Declaración sobre IA"),"ai-declaration")
    if not named{decl(tr("Funding","Financiación"),"funding");decl(tr("Conflicts of interest","Conflictos de interés"),"conflicts")}
    refs()
    if available("appendix"){pagebreak(weak:true);heading(numbering:none,tr("Appendix","Apéndice"));s("appendix")}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect(tr("Supplementary material","Material suplementario"),"supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect(tr("Cover letter","Carta de presentación"),"cover-letter")}
    }else if available("supplement"){block(tr("Supplementary material is supplied separately.","El material suplementario se facilita por separado."))}
  }
}
