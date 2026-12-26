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
  let school=tr([South-Eastern Finland University of Applied Sciences],[Kaakkois-Suomen ammattikorkeakoulu])
  let dtype=if val("degree")=="master"{tr([Master’s thesis],[Opinnäytetyö (ylempi AMK)])}else{tr([Bachelor’s thesis],[Opinnäytetyö])}
  set page(paper:"a4",margin:(left:42.5mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:arial,size:12pt,lang:tr("en","fi"),top-edge:.9em,bottom-edge:-.15em)
  set par(justify:false,leading:8.5pt,spacing:23pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:30pt,below:14pt,sticky:true)
  show heading:set par(justify:false,leading:3pt,first-line-indent:0pt)
  show heading.where(level:1):upper
  set table(align:left+top)
  show table:set par(justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Kuva]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Taulukko]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)")
  page(margin:10mm,numbering:none,{
    set align(center)
    set par(justify:false,leading:3pt,spacing:6pt)
    // Draw a plain border; no trademarked emblem or official image file is included.
    block(width:100%,height:100%,stroke:(paint:rgb("#e0f2f3"),thickness:3mm),inset:18mm,{
      v(14mm)
      text(size:16pt,names.join(linebreak()))
      v(1fr)
      block(width:100%,text(size:24pt,if local {upper(title)}else{title}))
      if val("subtitle")!=""{v(12pt);block(width:100%,text(size:20pt,val("subtitle")))}
      v(12pt)
      block(width:100%,text(size:16pt,dtype))
      if val("award")!=""{v(10pt);block(width:100%,text(size:16pt,val("award")))}
      if val("programme")!=""{v(10pt);block(width:100%,text(size:16pt,val("programme")))}
      if val("year")!=""{v(12pt);block(width:100%,text(size:16pt,val("year")))}
      v(1fr)
      block(width:100%,text(size:18pt,weight:"bold",school))
      v(35mm)
    })
  })
  if work {
    let summary(k,alt,fin)=if has(k) or (alt!=none and has(alt)){
      {
        align(left,block(width:100%,text(size:12pt,weight:"bold",if fin {[Kaakkois-Suomen ammattikorkeakoulu]}else{[South-Eastern Finland University of Applied Sciences]})))
        let tt=if fin and not local and val("title_local")!=""{val("title_local")}else if not fin and local and val("title_en")!=""{val("title_en")}else{title}
        let rows=((if fin {[Tutkintonimike]}else{[Degree title]},val("award")),(if fin{[Tekijä/Tekijät]}else{[Author(s)]},names.join([, ])),(if fin{[Työn nimi]}else{[Thesis title]},tt),(if fin{[Toimeksiantaja]}else{[Commissioned by]},val("commissioned_by")),(if fin{[Vuosi]}else{[Year]},val("year")),(if fin{[Sivut]}else{[Pages]},val("page_count")),(if fin{[Työn ohjaaja(t)]}else{[Supervisor(s)]},val("supervisor")))
        set par(justify:false,leading:2pt,spacing:2pt)
        grid(columns:(47mm,1fr),column-gutter:0pt,row-gutter:3pt,align:left+top,..rows.filter(r=>r.last() not in (none,[],[ ],"")).flatten())
      }
      block(width:100%,above:22pt,below:10pt,sticky:true,text(weight:"bold",if fin{[TIIVISTELMÄ]}else{[ABSTRACT]}))
      {
        set par(justify:false,leading:2pt,spacing:10pt)
        if alt!=none and has(alt) and has(k){s(alt);if s(alt)!=s(k){parbreak();s(k)}}
        else if has(k){s(k)}else{s(alt)}
        let keys=if fin{val("keywords_local")}else{val("keywords_en")}
        if keys!="" or meta.keywords_list.len()>0{
          v(1fr)
          block(width:100%,[ #strong(if fin{[Asiasanat:]}else{[Keywords:]}) #if keys!=""{keys}else{meta.keywords_list.join(", ")}])
        }
      }
      pagebreak(weak:true)
    }
    summary("abstract-fi",if local{"abstract"}else{none},true)
    summary("abstract-en",if not local{"abstract"}else{none},false)
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Table of Contents],[Sisällys]))
      show outline.entry:set block(above:2pt,below:8pt)
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+top)
    if has("abbreviations"){heading(numbering:none,tr([Abbreviations],[Lyhenteet]));s("abbreviations");pagebreak(weak:true)}
    if has("body"){s("body")}
    if has("acknowledgements") and not meta.is_blind {heading(numbering:none,tr([Acknowledgements],[Kiitokset]));s("acknowledgements")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Lähteet]))
      render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:12pt,hanging-indent:0pt)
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
