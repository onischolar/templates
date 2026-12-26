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
  let work = ("body","abstract","abstract-en","abstract-fi","acknowledgements","bibliography","appendix","declaration","abbreviations","special-symbols").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let arial=("Arial",)+latin-sans
  let school=tr([Seinäjoki University of Applied Sciences],[Seinäjoen ammattikorkeakoulu])
  let degree=if val("degree")=="master"{tr([Master’s thesis],[Opinnäytetyö (ylempi AMK)])}else{tr([Bachelor’s thesis],[Opinnäytetyö])}
  set page(paper:"a4",margin:(left:20mm,right:15mm,top:28mm,bottom:18mm),numbering:none)
  set text(font:arial,size:12pt,lang:tr("en","fi"),top-edge:.9em,bottom-edge:-.15em)
  set par(justify:false,leading:8.5pt,spacing:20.5pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:35pt,below:12pt,sticky:true)
  show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):upper
  show heading.where(level:4):set text(weight:"bold")
  show table:set par(justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2pt,spacing:2pt)
  show figure.caption:set align(left)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Kuvio]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Taulukko]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)")
  {
    set align(center)
    set par(justify:false,leading:3pt,spacing:5pt)
    text(size:16pt,weight:"bold",school)
    v(1fr)
    block(width:100%,text(size:14pt,names.sorted().join(linebreak())))
    v(15mm)
    block(width:100%,text(size:18pt,weight:"bold",title))
    if val("subtitle")!="" {v(6mm);block(width:100%,text(size:14pt,val("subtitle")))}
    v(1fr)
    block(width:100%,text(size:14pt,degree))
    if val("term")!="" {block(width:100%,text(size:14pt,val("term")))}
    if val("programme")!="" {block(width:100%,text(size:14pt,val("programme")))}
    v(1fr)
    place(bottom,block(width:100%,height:14mm,fill:rgb("#282147")))
  }
  if work{
    pagebreak(weak:true)
    set page(numbering:none,header:context align(right,[#(here().page() - (if has("declaration") and not meta.is_blind{1}else{0}))]),header-ascent:60%)
    if has("declaration") and not meta.is_blind {
      counter(page).update(1)
      heading(numbering:none,outlined:false,tr([Statement of student responsibility for the written work],[Lauseke opiskelijan vastuusta tekstin tuottajana]))
      s("declaration")
      pagebreak(weak:true)
    }
    let abs(k,alt,fin)=if has(k) or (alt!=none and has(alt)){
      let l=if fin {[Opinnäytetyön tiivistelmä]}else{[Thesis abstract]}
      block(width:100%,text(if fin {[SEINÄJOEN AMMATTIKORKEAKOULU]}else{[SEINÄJOKI UNIVERSITY OF APPLIED SCIENCES]}))
      heading(numbering:none,l)
      {
        set par(justify:false,leading:2pt,spacing:8pt)
        if val("programme")!="" {block(width:100%,[#if fin {[Tutkinto-ohjelma:]}else{[Degree programme:]} #val("programme")])}
        if val("option")!="" {block(width:100%,[#if fin {[Suuntautumisvaihtoehto:]}else{[Specialisation:]} #val("option")])}
        if names.len()>0 {block(width:100%,[#if fin {[Tekijä(t):]}else{[Author(s):]} #names.join([, ])])}
        let tt=if fin and not local and val("title_local")!="" {val("title_local")}else if not fin and local and val("title_en")!=""{val("title_en")}else{title}
        block(width:100%,[#if fin {[Työn nimi alaotsikkoineen:]}else{[Title of thesis:]} #tt])
        if val("supervisor")!=""{block(width:100%,[#if fin {[Ohjaaja:]}else{[Supervisor(s):]} #val("supervisor")])}
        grid(columns:(1fr,1fr,1fr),column-gutter:6pt,align:left+top,
          if val("year")!=""{[#if fin {[Vuosi:]}else{[Year:]} #val("year")]},
          if val("page_count")!=""{[#if fin {[Sivumäärä:]}else{[Number of pages:]} #val("page_count")]},
          if val("appendix_count")!=""{[#if fin {[Liitteiden lukumäärä:]}else{[Number of appendices:]} #val("appendix_count")]})
        line(length:100%,stroke:1pt)
      }
      {
        set par(justify:false,leading:2pt,spacing:12pt)
        if alt!=none and has(alt) and has(k){s(alt);if s(alt)!=s(k){parbreak();s(k)}}
        else if has(k){s(k)}else{s(alt)}
      }
      let keys=if fin {val("keywords_local")}else{val("keywords_en")}
      if keys!="" or meta.keywords_list.len()>0{
        v(1fr)
        block(width:100%,text(size:10pt,[#if fin {[Asiasanat:]}else{[Keywords:]} #if keys!=""{keys}else{meta.keywords_list.join(", ")}]))
      }
      pagebreak(weak:true)
    }
    abs("abstract-fi",if local{"abstract"}else{none},true)
    abs("abstract-en",if not local{"abstract"}else{none},false)
    context if query(heading.where(outlined:true)).len()>0{
      heading(numbering:none,tr([Contents],[Sisältö]))
      show outline.entry:set text(size:12pt,weight:"regular")
      show outline.entry:set block(above:4pt,below:6pt)
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    if has("abbreviations"){
      heading(numbering:none,tr([Terms and abbreviations],[Käytetyt termit ja lyhenteet]))
      s("abbreviations")
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()+query(figure.where(kind:table)).len()>=2{
      heading(numbering:none,tr([Figures and tables],[Kuva-, kuvio- ja taulukkoluettelo]))
      outline(title:none,target:figure.where(kind:image))
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    if has("special-symbols"){heading(numbering:none,tr([Special symbols],[Erikoismerkit]));s("special-symbols");pagebreak(weak:true)}
    if has("body"){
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
      render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:6pt,hanging-indent:12mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Liitteet]))
      context for (i,m) in query(<seamk-appendix-marker>).enumerate() {
        block(width:100%,link(m.location(),[#tr([Appendix],[Liite]) #(i+1). #m.value]))
      }
      pagebreak(weak:true)
      set page(numbering:none,header:context {
        let p=here().page()
        let starts=query(<seamk-appendix-marker>).map(e=>e.location().page())
        let after=starts.filter(x=>x>p)
        let stop=if after.len()>0{after.first()-1}else{query(<seamk-appendix-end>).last().location().page()}
        let before=starts.filter(x=>x<=p)
        let start=if before.len()>0{before.last()}else{p}
        align(right,[#(p - start + 1) (#(stop - start + 1))])
      },header-ascent:60%)
      counter(heading).update(0)
      set heading(numbering:(..nums)=>[#tr([Appendix],[Liite]) #numbering("1.1",..nums.pos())],outlined:false,supplement:tr([Appendix],[Liite]))
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        [#metadata(it.body)<seamk-appendix-marker>]
        it
      }
      s("appendix")
      [#metadata(none)<seamk-appendix-end>]
    }
  }
}
