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
  let school=tr([Oulu University of Applied Sciences],[Oulun ammattikorkeakoulu])
  let degree=if val("degree")=="master"{tr([Master’s thesis],[Opinnäytetyö (ylempi AMK)])}else{tr([Bachelor’s thesis],[Opinnäytetyö (AMK)])}
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:arial,size:12pt,lang:tr("en","fi"),top-edge:.9em,bottom-edge:-.15em)
  set par(justify:true,leading:8.5pt,spacing:20.5pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:32pt,below:24pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:0pt,below:42pt)
  show heading.where(level:1):upper
  show heading.where(level:4):set text(weight:"regular")
  set table(align:left+top)
  show table:set par(justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:12pt,style:"italic")
  show figure.caption:set par(justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set align(left)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([FIGURE],[KUVA]))
  show figure.where(kind:table):set figure(supplement:tr([TABLE],[TAULUKKO]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption: set figure.caption(separator:[. ])
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)")
  {
    set par(justify:false,leading:3pt,spacing:3pt)
    align(center,text(size:15pt,weight:"bold",fill:rgb("#ee8c10"),school))
    block(width:100%,height:222mm,{
      v(1fr)
      block(width:100%,text(size:14pt,weight:"bold",upper(title)))
      if val("subtitle")!="" {block(width:100%,val("subtitle"))}
      v(1fr)
      block(width:100%, names.join(linebreak()))
      block(width:100%,degree)
      if val("term")!="" {block(width:100%,val("term"))}
      if val("programme")!="" {block(width:100%,val("programme"))}
      block(width:100%,school)
      v(40mm)
    })
  }
  if work {
    pagebreak(weak:true)
    set page(numbering:"1",number-align:center+bottom)
    let front-abs(k,other,fin)=if has(k) or (other!=none and has(other)){
      heading(numbering:none,outlined:false,if fin {[Tiivistelmä]}else{[Abstract]})
      {
        set par(justify:false,leading:2pt,spacing:2pt)
        block(width:100%,if fin {[Oulun ammattikorkeakoulu]}else{[Oulu University of Applied Sciences]})
        if val("programme")!="" {block(width:100%,val("programme"))}
        if val("option")!="" {block(width:100%,val("option"))}
        v(9pt)
        if names.len()>0 {block(width:100%,[#if fin {[Tekijä(t):]}else{[Author(s):]} #names.join([, ])])}
        let tt=if fin and not local and val("title_local")!="" {val("title_local")}else if not fin and local and val("title_en")!=""{val("title_en")}else{title}
        block(width:100%,[#if fin {[Opinnäytetyön otsikko:]}else{[Title of thesis:]} #tt])
        if val("term")!="" {block(width:100%,[#if fin {[Työn valmistumislukukausi ja -vuosi:]}else{[Term and year of completion:]} #val("term")])}
        if val("pages")!=""{block(width:100%,[#if fin {[Sivumäärä:]}else{[Number of pages:]} #val("pages")])}
      }
      v(16pt)
      {
        set par(justify:true,leading:2pt,spacing:12pt)
        if other!=none and has(other) and has(k){s(other);if s(other)!=s(k){parbreak();s(k)}}
        else if has(k){s(k)}else{s(other)}
        let keys=if fin {val("keywords_local")}else{val("keywords_en")}
        if keys!="" {v(18pt);block(width:100%,[#if fin {[Asiasanat:]}else{[Keywords:]} #keys])}
        else if meta.keywords_list.len()>0 {v(18pt);block(width:100%,[#if fin {[Asiasanat:]}else{[Keywords:]} #meta.keywords_list.join(", ")])}
      }
      pagebreak(weak:true)
    }
    front-abs("abstract-fi",if local{"abstract"}else{none},true)
    front-abs("abstract-en",if not local{"abstract"}else{none},false)
    context if query(heading.where(outlined:true)).len()>0{
      heading(numbering:none,outlined:false,tr([Contents],[Sisällys]))
      show outline.entry:set block(above:2pt,below:4pt)
      outline(title:none,depth:3,indent:13pt)
      pagebreak(weak:true)
    }
    if has("abbreviations"){
      heading(numbering:none,tr([Glossary],[Sanasto]))
      s("abbreviations")
      pagebreak(weak:true)
    }
    if has("body"){
      show heading.where(level:1):it=>{if it.numbering!=none{pagebreak(weak:true)};it}
      show heading.where(level:4):set heading(numbering:none,outlined:false)
      show heading.where(level:5):set heading(numbering:none,outlined:false)
      show heading.where(level:6):set heading(numbering:none,outlined:false)
      s("body")
    }
    if has("acknowledgements") and not meta.is_blind{
      heading(numbering:none,tr([Acknowledgements],[Kiitokset]))
      s("acknowledgements")
    }
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Lähteet]))
      render-bib(s("bibliography"),size:12pt,leading:8.5pt,entry-spacing:8.5pt,hanging-indent:0pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Liitteet]))
      context for (i,m) in query(<oamk-appendix-entry>).enumerate(){
        block(width:100%,link(m.location(),[#tr([Appendix],[Liite]) #(i+1) #m.value]))
      }
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..n)=>[#tr([Appendix],[Liite]) #numbering("1.1",..n.pos())],outlined:false,supplement:tr([Appendix],[Liite]))
      show heading.where(level:1):it=>{pagebreak(weak:true);[#metadata(it.body)<oamk-appendix-entry>];it}
      s("appendix")
    }
  }
}
