#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let de=meta.lang_code=="de"
  let words(en,ger)=if de{ger}else{en}
  let named=not meta.is_blind and mode in ("manuscript","complete","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=5.9pt
  let paragraph-gap=5.9pt
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  set heading(numbering:(..ns)=>ns.pos().map(str).join(".")+(if ns.pos().len()==1{"."}else{""}))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:none
  show footnote:f=>[ (#f.body)]
  let table-body(body,after:none)={body;if after!=none{after}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);if p.kind==image and mode=="complete"{let a=actual-alt(p.body,p.title).filter(has).dedup();if a.len()>0{block([#words("Alt text:","Alternativtext:") #a.join("; ")])}}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,strong(text(size:14pt,t)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,words([References],[Literatur]))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if not de and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,strong(a.name))
      if units.len()>0{block(units.join("; "))}
      let fields=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if fields.len()>0{block(fields.join("; "))}
    }
    let contact=people.filter(a=>a.at("corresponding",default:false))
    if contact.len()==0 and people.len()==1{contact=people}
    for a in contact{
      block(width:100%,above:6pt,strong(words("Corresponding author","Korrespondenzadresse")))
      block([#a.name#if has(a.at("address",default:"")){linebreak();a.address}#if has(a.at("email",default:"")){linebreak();a.email}])
    }
    section(words("Contact details","Kontaktdaten"),"contact-details")
    section(words("Present address","Aktuelle Anschrift"),"present-address")
  }
  let abstract()={
    let parts=((words("Objective","Zielsetzung"),"abstract_objective"),(words("Methodology","Methodik"),"abstract_methodology"),(words("Results","Ergebnisse"),"abstract_results"),(words("Conclusion","Schlussfolgerung"),"abstract_conclusion"))
    if present("abstract") or parts.any(v=>has(g(v.at(1)))){
      heading(numbering:none,words([Abstract],[Zusammenfassung]))
      for (t,k) in parts{if has(g(k)){block([#strong(t): #g(k)])}}
      if present("abstract"){s("abstract")}
    }
    if meta.keywords_list.len()>0{block([#strong(words("Keywords:","Schlüsselwörter:")) #meta.keywords_list.join(", ")])}
    if has(g("translated_title")){block(width:100%,above:6pt,strong(g("translated_title")))}
    if present("abstract-translated"){heading(numbering:none,words([Zusammenfassung],[Abstract]));s("abstract-translated")}
    if has(g("translated_keywords")){block([#strong(words("Schlüsselwörter:","Keywords:")) #g("translated_keywords")])}
  }
  let appendix()=if present("appendix"){section(words("Appendix","Anhang"),"appendix")}
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[#words([Table],[Tabelle]) #n #words([is supplied separately.],[wird separat eingereicht.])])}
          else{block(width:100%,above:6pt,below:6pt,[#words([Figure],[Abbildung]) #n #words([is supplied separately.],[wird separat eingereicht.])])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,words([Uncaptioned table is supplied separately.],[Tabelle ohne Titel wird separat eingereicht.]))}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{words([Figure captions],[Abbildungslegenden])}else{words([Table captions],[Tabellenlegenden])})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){table-body(caption)};if kind==image and r.alt-values.filter(has).len()>0{block([#words("Alt text:","Alternativtext:") #r.alt-values.filter(has).join("; ")])}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
        if r.alt-values.filter(has).len()>0{block([#words("Alt text:","Alternativtext:") #r.alt-values.filter(has).join("; ")])}
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }
  let body-flow(x)=if has(x){x}
  let main-text()={body-flow(s("body"));s("figures");s("tables");appendix()}
  let declarations()={
    if named{
      for (t,k) in ((words("Acknowledgments","Danksagung"),"acknowledgements"),(words("Funding","Förderung"),"funding"),(words("Competing interests","Interessenkonflikte"),"conflicts"),(words("Author contributions","Autorenbeiträge"),"author-contributions"),(words("Ethical approval","Ethikvotum"),"ethics"),(words("Consent","Einwilligung"),"consent"),(words("Data availability","Datenverfügbarkeit"),"data-availability"),(words("AI disclosure","KI-Erklärung"),"ai-declaration"),(words("Translation declaration","Übersetzungserklärung"),"translation-declaration")){section(t,k)}
    }else{
      for (t,k) in ((words("Competing interests","Interessenkonflikte"),"conflicts-blind"),(words("Data availability","Datenverfügbarkeit"),"data-availability-blind"),(words("Ethical approval","Ethikvotum"),"ethics-blind"),(words("Consent","Einwilligung"),"consent-blind"),(words("AI disclosure","KI-Erklärung"),"ai-declaration-blind")){section(t,k)}
    }
  }
  if mode in ("artwork","figures","tables","captions"){
    title(t:if mode=="artwork"{words([Tables and figures],[Tabellen und Abbildungen])}else if mode=="tables"{words([Tables],[Tabellen])}else if mode=="captions"{words([Captions],[Legenden])}else{words([Figures],[Abbildungen])})
    capture(main-text(),source-only:true,tables:mode!="figures",images:mode!="tables")
    if mode in ("artwork","tables"){deferred(table)}
    if mode in ("artwork","figures"){deferred(image,artwork:true)}
    if mode=="captions"{deferred(image,captions-only:true);deferred(table,captions-only:true)}
    if mode in ("artwork","captions","figures"){section(words("Figure captions","Abbildungslegenden"),"figure-legends")}
    if mode in ("artwork","captions","tables"){section(words("Table captions","Tabellenlegenden"),"table-legends")}
  }else if mode=="cover"{
    title();if named{identity();section(words("Cover letter","Anschreiben"),"cover-letter");declarations()}
  }else if mode=="supplement"{
    title(t:words([Supplementary material],[Ergänzendes Material]));s("supplement")
  }else{
    title()
    if named{identity()}
    abstract()
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true)}
    section(words("Abbreviations","Abkürzungen"),"abbreviations")
    declarations()
    refs()
    if mode!="complete"{deferred(table,captions-only:true);deferred(image,captions-only:true);section(words("Table notes","Tabellenanmerkungen"),"table-legends");section(words("Figure captions","Abbildungslegenden"),"figure-legends")}
    
    if mode=="complete"{
      section(words("Figure captions","Abbildungslegenden"),"figure-legends")
      section(words("Table captions","Tabellenlegenden"),"table-legends")
      section(words("Supplementary material","Ergänzendes Material"),"supplement")
      if named{section(words("Cover letter","Anschreiben"),"cover-letter")}
    }else{
      if present("supplement"){notice(words([Supplementary material is supplied separately.],[Ergänzendes Material wird separat eingereicht.]))}
      if named and present("cover-letter"){notice(words([Cover letter is supplied separately.],[Anschreiben wird separat eingereicht.]))}
    }
  }
}
