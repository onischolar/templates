#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = meta.at(k, default: "")
  let filled(k) = val(k) not in (none,"",[])
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let cs = val("document_language") not in ("en","en-cs")
  let cover-cs = val("document_language") != "en"
  let duplex = val("print_mode") == "duplex"
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).filter(x=>x not in (none,""))} else {()}
  let tr(c,e) = if cs {c}else{e}
  let ctr(c,e) = if cover-cs {c}else{e}
  let degree = val("degree")
  let type-cs = if degree=="bachelor" {[Bakalářská práce]}else if degree=="doctoral" {[Disertační práce]}else{[Diplomová práce]}
  let type-en = if degree=="bachelor" {[Bachelor's Thesis]}else if degree=="doctoral" {[Doctoral Dissertation]}else{[Master's Thesis]}
  let title-ok = meta.title not in (none,"",[])
  let title-cs = if cs {meta.title}else{val("translated_title")}
  let title-en = if cs {val("translated_title")}else{meta.title}
  let blue = rgb("#0000cc")
  let work = ("abstract","abstract-cs","abstract-en","declaration","acknowledgements","abbreviations","body","bibliography","data-availability","appendix").any(has)
  let jump(odd:false) = if odd and duplex {
    [#metadata(none)<muni-recto-end>]
    pagebreak(to:"odd",weak:true)
  }else{pagebreak(weak:true)}
  let blank(p) = duplex and calc.even(p) and query(<muni-recto-end>).any(x=>x.location().page()==p - 1)
  let art(k) = {
    show figure:set figure(numbering:none,outlined:false)
    show figure.caption:_=>none
    s(k)
  }
  let name-text = if names.len()>0 {names.join(", ")}else{[]}
  let short-title = if filled("running_title"){val("running_title")}else if title-ok{meta.title}else{[]}
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if title-ok{meta.title}else{ctr(type-cs,type-en)},author:names)
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:33mm,bottom:25mm),numbering:none)
  set text(font:latin-sans,size:14pt,lang:ctr("cs","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,justify:false)
  {
    align(center,{
      if has("institution-mark"){
        block(width:220pt,art("institution-mark"))
      }else{
        text(fill:blue,weight:"bold",size:22pt,tracking:3pt,ctr([MASARYKOVA\ UNIVERZITA],[MASARYK\ UNIVERSITY]))
      }
      v(19pt)
      text(size:13pt,ctr([FILOZOFICKÁ FAKULTA],[FACULTY OF ARTS]))
      v(47pt)
      if title-ok{block(text(size:29pt,weight:"bold",fill:blue,meta.title))}
      v(62pt)
      text(size:14pt,ctr(type-cs,type-en))
      if names.len()>0{
        v(61pt)
        block(text(size:18pt,upper(name-text)))
      }
      if named and (filled("supervisor") or filled("department_cs") or filled("department_en") or filled("program_cs") or filled("program_en") or filled("year")){
        v(1fr)
        if filled("supervisor"){block([#ctr([Vedoucí práce:],[Supervisor:]) #val("supervisor")])}
        v(12pt)
        if filled(ctr("department_cs","department_en")){block(val(ctr("department_cs","department_en")))}
        if filled(ctr("program_cs","program_en")){block(val(ctr("program_cs","program_en")))}
        if filled("year"){v(52pt);block([#ctr([Brno],[Brno]) #val("year")])}
        v(47pt)
      }
    })
  }
  if work{
    if has("faculty-mark"){
      jump(odd:true)
      align(center+horizon,block(width:110pt,art("faculty-mark")))
      counter(page).update(1)
    }
    jump()
    set page(margin:if duplex{(inside:35mm,outside:20mm,top:35mm,bottom:25mm)}else{(left:35mm,right:20mm,top:35mm,bottom:25mm)},
      numbering:"1",footer:context{if not blank(here().page()){set text(font:latin-serif,size:10pt);align(if duplex and calc.rem(here().page(),2)==0{left}else{right},counter(page).display("1"))}},
      header:context{
        let active=query(heading.where(level:1,outlined:true)).filter(x=>x.location().page()<=here().page())
        let title=if active.len()>0 {active.last().body}else{short-title}
        set text(font:latin-sans,size:10pt)
        if not blank(here().page()) and title not in (none,"",[],[ ]){align(if duplex and calc.rem(here().page(),2)==0{left}else{right},upper(title));line(length:100%,stroke:.5pt)}
      })
    set text(font:latin-serif,size:12pt,lang:tr("cs","en"))
    set par(leading:3pt,spacing:3pt,first-line-indent:24pt,justify:true)
    show heading:set par(first-line-indent:0pt)
    show heading:set text(font:latin-sans,fill:blue,size:14pt,weight:"regular")
    show heading:set block(above:14pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:17pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,weight:"regular")
    let front-title(t)=heading(level:1,numbering:none,outlined:false,t)
    let record(czech)={
      let l(c,e)=if czech{c}else{e}
      front-title(l([Bibliografický záznam],[Bibliographic record]))
      set par(first-line-indent:0pt,justify:false)
      let row(k,body)=if body not in (none,"",[],[ ]){(text(weight:"bold",fill:blue,k),body)}else{()}
      let rows = (
        if named and names.len()>0{row(l([Autor:],[Author:]),[#name-text\ #l([Filozofická fakulta],[Faculty of Arts])\ #l([Masarykova univerzita],[Masaryk University])#if filled(l("department_cs","department_en")){linebreak();val(l("department_cs","department_en"))}])}else{()},
        row(l([Název práce:],[Title of Thesis:]),if czech{title-cs}else{title-en}),
        row(l([Studijní program:],[Degree Programme:]),val(l("program_cs","program_en"))),
        row(l([Studijní obor:],[Field of Study:]),val(l("field_cs","field_en"))),
        if named{row(l([Vedoucí práce:],[Supervisor:]),val("supervisor"))}else{()},
        row(l([Rok:],[Year:]),val("year")),
        row(l([Počet stran:],[Number of Pages:]),context str(counter(page).final().first() + if has("faculty-mark"){if duplex{2}else{1}}else{0})),
        row(l([Klíčová slova:],[Keywords:]),if filled(l("keywords_cs","keywords_en")){val(l("keywords_cs","keywords_en"))}else if (czech==cs) and meta.keywords_list.len()>0{meta.keywords_list.join(", ")}else{[]})
      )
      grid(columns:(112pt,1fr),gutter:10pt,row-gutter:8pt,align:left+top,..rows.flatten())
      jump()
    }
    if has("abstract") or has("abstract-cs") or has("abstract-en") or filled("translated_title"){
      if title-cs not in (none,"",[]) or filled("program_cs") or filled("department_cs") or filled("field_cs") or filled("keywords_cs") or (cs and meta.keywords_list.len()>0){record(true)}
      if title-en not in (none,"",[]) or filled("program_en") or filled("department_en") or filled("field_en") or filled("keywords_en") or (not cs and meta.keywords_list.len()>0){record(false)}
    }
    if has("abstract-cs") or (cs and has("abstract")){
      front-title([Anotace])
      s(if has("abstract-cs"){"abstract-cs"}else{"abstract"})
      jump(odd:not (has("abstract-en") or (not cs and has("abstract"))))
    }
    if has("abstract-en") or (not cs and has("abstract")){
      front-title([Abstract])
      s(if has("abstract-en"){"abstract-en"}else{"abstract"})
      jump(odd:true)
    }
    if named and has("declaration"){
      v(1fr)
      front-title(tr([Čestné prohlášení],[Declaration]))
      s("declaration")
      v(22pt)
      grid(columns:(1fr,1fr),align:(left,right),val("declaration_date"),if names.len()>0{align(center,block(width:175pt,[#line(length:100%,stroke:.4pt+gray)\ #text(hyphenate:false,name-text)]))}else{[]})
      v(42pt)
      jump(odd:true)
    }
    if named and has("acknowledgements"){
      v(1fr)
      front-title(tr([Poděkování],[Acknowledgements]))
      s("acknowledgements")
      v(42pt)
      jump(odd:true)
    }
    context if query(heading.where(outlined:true)).len()>0{
      front-title(tr([Obsah],[Contents]))
      set par(first-line-indent:0pt,justify:false,spacing:4pt)
      outline(title:none,depth:2,indent:1em)
      jump(odd:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      heading(level:1,numbering:none,tr([Seznam obrázků],[List of Figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
      jump(odd:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      heading(level:1,numbering:none,tr([Seznam tabulek],[List of Tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
      jump(odd:true)
    }
    if has("abbreviations"){
      heading(level:1,numbering:none,tr([Seznam pojmů a zkratek],[List of Terms and Abbreviations]))
      s("abbreviations")
      jump(odd:true)
    }
    if has("appendix"){
      heading(level:1,numbering:none,tr([Seznam příloh],[List of Appendices]))
      outline(title:none,target:selector(heading.where(level:1)).after(<muni-appendix-start>))
      jump()
    }
    set heading(numbering:"1.1",supplement:tr([Kapitola],[Chapter]))
    show heading.where(level:1):h=>{
      jump()
      h
    }
    set figure(gap:5pt)
    show figure.where(kind:table):set figure(supplement:tr([Tab.],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Obr.],[Figure]))
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show figure.caption:set block(width:100%,sticky:true,below:6pt)
    show figure.caption:set align(left)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)")
    if has("body"){s("body")}
    if has("bibliography"){
      heading(level:1,numbering:none,tr([Použité zdroje],[References]))
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:5pt,hanging-indent:24pt)
    }
    if has("data-availability"){
      heading(level:1,numbering:none,tr([Dostupnost výzkumných dat],[Research Data Availability]))
      s("data-availability")
    }
    if has("appendix"){
      [#metadata(none)<muni-appendix-start>]
      counter(heading).update(0)
      set heading(numbering:(..n)=>[#tr([Příloha],[Appendix]) #numbering("A.1",..n.pos())],supplement:none)
      s("appendix")
    }
  }
}
