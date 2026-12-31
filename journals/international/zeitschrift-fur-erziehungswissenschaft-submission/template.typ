#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.75in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revised","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  let german=meta.lang_code=="de"
  let loc(de,en)=if german{de}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=3.87pt
  let paragraph-gap=lead
  set par(first-line-indent:.5in,leading:lead,spacing:paragraph-gap,justify:false)
  set enum(numbering:"1.",indent:0pt,body-indent:.5em)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:loc([Abb.],[Fig.]))
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show image.where(alt:none):set image(alt:loc("Beschreibung fehlt.","Description not supplied."))
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell.where(y:0):set text(style:"italic")
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:none
  show footnote:f=>{
    counter("zfe-note").step()
    context{let n=counter("zfe-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<zfe-endnote>]}
  }
  let notes()=context{
    let entries=query(selector(<zfe-endnote>).before(here()))
    if entries.len()>0 or present("endnotes"){
      heading(numbering:none,loc([Anmerkungen],[Notes]))
      set text(size:10pt)
      set par(leading:3.2pt,spacing:3.2pt,first-line-indent:0pt)
      for m in entries{block(width:100%,[#m.value.n. #m.value.body])}
      s("endnotes")
    }
  }
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let image-description(c)={if c==none{return ()};if c.func()==image{return (c.at("alt",default:none),)};let kids=c.at("children",default:());if c.has("body"){kids.push(c.body)};kids.map(image-description).flatten()}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,t))}
  let notice(de,en)=block(width:100%,above:6pt,below:6pt,text(style:"italic",loc(de,en)))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,loc([Literatur],[References]))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note","present_address").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (#loc([Korrespondierende Person],[Corresponding author]))]}#for v in details{linebreak();v}])
      }
    }
    section(loc([Kontaktdaten],[Contact details]),"contact-details")
    section(loc([Aktuelle Adresse],[Present address]),"present-address")
  }
  let translated-title()=if has(g("translated_title")){title(t:g("translated_title"))}
  let keywords()=if meta.keywords_list.len()>0{block([#strong(loc([Schlüsselwörter:],[Keywords:])) #meta.keywords_list.join(", ")])}
  let abstract()={
    if present("abstract"){heading(numbering:none,loc([Zusammenfassung],[Abstract]));s("abstract");parbreak()}
    keywords()
    translated-title()
    if present("abstract-translated"){
      heading(numbering:none,loc([Abstract],[Zusammenfassung]))
      s("abstract-translated");parbreak()
    }
    if has(g("translated_keywords")){block([#strong(loc([Keywords:],[Schlüsselwörter:])) #g("translated_keywords")])}
  }
  let appendix()=if present("appendix"){
    let content=s("appendix")
    let pieces=content.at("children",default:(content,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(supplement:loc([Anhang],[Appendix]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(loc([Anhang],[Appendix]))}
        pieces.slice(start,stop).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Tab. #n #loc([hier einfügen],[here])\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[\[#loc([Abb.],[Fig.]) #n #loc([hier einfügen],[here])\]]))}

        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,loc([Tabelle ohne Titel wird separat eingereicht.],[Uncaptioned table supplied separately.])))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0 and mode!="captions"{pagebreak(weak:true);heading(numbering:none,if kind==image{loc([Abbildungsbeschriftungen],[Figure captions])}else{loc([Tabellenbeschriftungen],[Table captions])})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#if kind==table{[Tab. ]}else{loc([Abb. ],[Fig. ])}#str(r.n) #if r.title!=none{r.title}])}
      if captions-only{caption}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:loc([Abb.],[Fig.]),numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:loc([Abb.],[Fig.]))
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={s("body");s("figures");s("tables")}
  let cover-page()={
    title()
    identity()
    if named{
      if has(g("academic_titles")){block([#loc([Akademische Titel:],[Academic titles:]) #g("academic_titles")])}
      heading(numbering:none,loc([Interessenkonflikt],[Conflict of Interest])); s("conflicts"); parbreak()
      heading(numbering:none,loc([Förderung],[Funding])); s("funding"); parbreak()
      section(loc([Danksagung],[Acknowledgements]),"acknowledgements")
      section(loc([Ethik],[Ethics]),"ethics")
      section(loc([Einwilligung],[Consent]),"consent")
      section(loc([Datenverfügbarkeit],[Data availability]),"data-availability")
      section(loc([KI-Offenlegung],[AI disclosure]),"ai-use")
    }
  }
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{loc([Tabellen],[Tables])}else if mode=="captions"{loc([Abbildungsbeschriftungen],[Figure captions])}else{loc([Abbildungen],[Illustrations])})
    capture({main-text();appendix()},source-only:true,tables:mode in ("tables","captions"),images:mode!="tables")
    if mode=="tables"{deferred(table);section(loc([Tabellenanmerkungen],[Table notes]),"table-legends")}
    else if mode=="captions"{deferred(image,captions-only:true);section(loc([Abbildungsbeschriftungen],[Figure captions]),"figure-legends")}
    else{deferred(image,artwork:true)}
  }else if mode=="title"{cover-page()}
  else if mode=="appendix"{title(t:loc([Anhang],[Appendix]));appendix();notes()}
  else if mode=="supplement"{title(t:loc([Ergänzende Materialien],[Supplementary material]));s("supplement");s("supplementary");notes()}
  else{
    if named and (people.len()>0 or ("conflicts","funding","contact-details").any(present)){cover-page();pagebreak(weak:true)}
    title();abstract()
    if mode=="complete"{main-text();appendix()}else{
      capture(main-text(),tables:true)
      if present("appendix"){notice("Anhang wird separat eingereicht.","Appendix is supplied separately.")}
    }
    if not named{section(loc([Ethik],[Ethics]),"ethics-blind");section(loc([Einwilligung],[Consent]),"consent-blind");section(loc([Datenverfügbarkeit],[Data availability]),"data-availability-blind");section(loc([KI-Offenlegung],[AI disclosure]),"ai-use-blind")}
    if mode=="complete"{section(loc([Ergänzende Materialien],[Supplementary material]),"supplement");s("supplementary");parbreak()}
    else if present("supplement") or present("supplementary"){notice("Ergänzende Materialien werden separat eingereicht.","Supplementary material is supplied separately.")}
    notes()
    refs()
    if mode=="complete"{section(loc([Abbildungsbeschriftungen],[Figure captions]),"figure-legends");section(loc([Tabellenanmerkungen],[Table notes]),"table-legends")}
    else{if present("figure-legends"){notice("Abbildungsbeschriftungen werden separat bereitgestellt.","Figure captions are exported separately.")};if present("table-legends"){notice("Tabellenanmerkungen werden separat bereitgestellt.","Table notes are exported separately.")}}
  }
}
