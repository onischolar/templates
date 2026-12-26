#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(n => n not in (none, "")) }
  let title = meta.at("title", default: "")
  let local = val("language") == "fi"
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","abstract-en","abstract-fi","acknowledgements","bibliography","appendix","ai_statement","original_publications","contribution","article-title-pages","abbreviations","summary","dedication").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let arial=("Arial",)+latin-sans
  let school=tr([Turku University of Applied Sciences],[Turun ammattikorkeakoulu])
  let dtype=if val("degree")=="master"{tr([Master’s Thesis],[Opinnäytetyö (YAMK)])}else{tr([Bachelor’s Thesis],[Opinnäytetyö (AMK)])}
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:30mm,bottom:27mm),numbering:none,
    footer:align(left,text(font:arial,size:12pt,[#tr([Turku UAS thesis],[Turun AMK:n opinnäytetyö]) #if names.len()>0{[ | #names.join([, ])]}])))
  set text(font:arial,size:12pt,lang:tr("en","fi"),top-edge:.9em,bottom-edge:-.15em)
  set par(justify:val("justify")=="justify",leading:8.5pt,spacing:22pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:32pt,below:22pt,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  set table(align:left+top)
  show table:set par(justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set align(left)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Kuva]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Taulukko]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)")
  {
    set par(justify:false,leading:4pt,spacing:12pt)
    block(width:100%,dtype)
    if val("programme")!=""{block(width:100%,val("programme"))}
    if val("year")!=""{block(width:100%,val("year"))}
    v(1fr)
    block(width:100%,inset:(left:22mm),{
      if names.len()>0 {block(width:100%,names.join(linebreak()))}
      block(width:100%,text(size:24pt,title))
      if val("subtitle")!="" {block(width:100%,text(size:16pt,[– #val("subtitle")]))}
    })
    v(1fr)
    align(center,text(size:16pt,weight:"bold",school))
    v(20mm)
  }
  if work{
    pagebreak(weak:true)
    let summary(k,alt,fin)=if has(k) or (alt!=none and has(alt)){
      let dt=if fin{if val("degree")=="master"{[Opinnäytetyö (YAMK)]}else{[Opinnäytetyö (AMK)]}}else{if val("degree")=="master"{[Master’s Thesis]}else{[Bachelor’s Thesis]}}
      {
        set par(justify:false,leading:2pt,spacing:13pt)
        block(width:100%,[#dt | #if fin{[Tiivistelmä]}else{[Abstract]}])
        block(width:100%,if fin{[Turun ammattikorkeakoulu]}else{[Turku University of Applied Sciences]})
        if val("programme")!="" {block(width:100%,val("programme"))}
        if val("year")!="" or val("page_count")!=""{block(width:100%,[#val("year") #if val("page_count")!=""{[| #val("page_count") #if fin{[sivua]}else{[pages]}]}])}
        v(10pt)
        if names.len()>0{block(width:100%,text(size:14pt,names.join([, ])))}
        v(7pt)
        let tt=if fin and not local and val("title_local")!=""{val("title_local")}else if not fin and local and val("title_en")!=""{val("title_en")}else{title}
        block(width:100%,text(size:18pt,tt))
        if val("subtitle")!=""{block(width:100%,text(size:14pt,[– #val("subtitle")]))}
      }
      v(19pt)
      {
        set par(justify:val("justify")=="justify",leading:6pt,spacing:12pt)
        if alt!=none and has(alt) and has(k){s(alt);if s(alt)!=s(k){parbreak();s(k)}}
        else if has(k){s(k)}else{s(alt)}
        let keys=if fin{val("keywords_local")}else{val("keywords_en")}
        if keys!="" or meta.keywords_list.len()>0{
          v(7pt)
          block(width:100%,if fin{[Asiasanat:]}else{[Keywords:]})
          block(width:100%,if keys!=""{keys}else{meta.keywords_list.join(", ")})
        }
      }
      pagebreak(weak:true)
    }
    summary("abstract-fi",if local{"abstract"}else{none},true)
    summary("abstract-en",if not local{"abstract"}else{none},false)
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Contents],[Sisältö]))
      show outline.entry:set text(size:12pt,weight:"regular")
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):set block(above:13pt,below:4pt)
      show outline.entry:set block(above:2pt,below:4pt)
      show outline.entry:set outline.entry(fill:none)
      outline(title:none,depth:3,indent:12pt)
      if query(figure.where(kind:image)).len()>0{
        heading(numbering:none,outlined:false,tr([Figures],[Kuvat]))
        outline(title:none,target:figure.where(kind:image) )
      }
      if query(figure.where(kind:table)).len()>0{
        heading(numbering:none,outlined:false,tr([Tables],[Taulukot]))
        outline(title:none,target:figure.where(kind:table) )
      }
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:right+top)
    if has("abbreviations"){heading(numbering:none,tr([Abbreviations and glossary],[Käytetyt lyhenteet ja sanasto]));s("abbreviations");pagebreak(weak:true)}
    if has("body"){show heading.where(level:1):it=>{if it.numbering!=none{pagebreak(weak:true)};it};s("body")}
    if has("acknowledgements") and not meta.is_blind{heading(numbering:none,tr([Acknowledgements],[Kiitokset]));s("acknowledgements")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Lähteet]))
      render-bib(s("bibliography"),size:12pt,leading:8.5pt,entry-spacing:8.5pt,hanging-indent:12mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Liitteet]))
      counter(heading).update(0)
      set heading(numbering:(..n)=>[#tr([Appendix],[Liite]) #numbering("1.1",..n.pos())],supplement:tr([Appendix],[Liite]))
      s("appendix")
    }
  }
}
