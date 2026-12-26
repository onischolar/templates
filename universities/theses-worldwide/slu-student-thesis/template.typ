#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let sv=val("language")=="sv"
  let tr(a,b,l:sv)=if l {a}else{b}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let school=tr([Sveriges lantbruksuniversitet],[Swedish University of Agricultural Sciences])
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let spaced=val("paragraph_style")=="space"
  let work=("abstract","abstract-en","abstract-sv","body","bibliography","appendix","popular-summary","abbreviations","acknowledgements").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {school}else{title},author:names)
  set page(paper:"a4",margin:(x:35mm,top:15mm,bottom:30mm),numbering:none)
  set text(font:serif,size:12pt,lang:if sv {"sv"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:4pt,spacing:if spaced {16pt}else{4pt},first-line-indent:if spaced {0pt}else{14.2pt})
  block(width:100%,height:100%,{
    set text(font:sans)
    set par(justify:false,leading:3pt,spacing:0pt,first-line-indent:0pt)
    place(bottom+left,move(dx:-35mm,dy:30mm,block(width:210mm,height:95mm,{
      place(top+left,polygon((0pt,40mm),(210mm,0pt),(210mm,95mm),(0pt,95mm),fill:rgb("#084b49"),stroke:none))
      place(top+left,polygon((0pt,37mm),(210mm,0pt),(210mm,4mm),(0pt,44mm),fill:rgb("#b8d400"),stroke:none))
    })))
    v(10mm)
    text(size:22pt,weight:"bold",fill:rgb("#006b55"),school)
    let core=block(width:100%,{
      text(size:26pt,weight:"bold",title)
      if val("subtitle")!="" {v(4pt);text(size:18pt,val("subtitle"))}
      v(8pt)
      line(length:100%,stroke:1.6pt)
      if names.len()>0 {v(5pt);text(size:14pt,names.join(linebreak()))}
    })
    context {
      let h=measure(core,width:140mm).height
      v(calc.max(8pt,calc.min(52mm,93mm-h)))
      core
    }
    v(1fr)
    set text(size:9pt)
    [#tr([Examensarbete/Självständigt arbete],[Degree project/Independent project]) #if val("credits")!="" {[• #val("credits") #tr([hp],[credits])]}]
    linebreak()
    [#school, SLU]
    if val("programme")!="" {linebreak();val("programme")}
    if val("year")!="" {linebreak();val("year")}
    v(57mm)
  })
  if work {
    pagebreak(weak:true)
    set page(margin:(x:35mm,y:30mm),numbering:none)
    {
      set text(font:sans,size:9pt)
      set par(justify:false,leading:3pt,spacing:0pt,first-line-indent:0pt)
      text(size:14pt,[#title #if val("subtitle")!="" {val("subtitle")}])
      let translated=val(if sv {"title_en"}else{"title_sv"})
      if translated!="" {v(4pt);text(size:10pt,style:"italic",translated)}
      if names.len()>0 {v(10pt);text(size:12pt,names.join(linebreak()))}
      let field(k,v)=if v not in (none,"",[],[ ]) {(strong(k),v)}else{()}
      v(20pt)
      if named {
        grid(columns:(46mm,1fr),align:left+top,gutter:2pt,
          ..field(tr([Handledare:],[Supervisor:]),val("supervisor")),
          ..field(tr([Bitr. handledare:],[Assistant supervisor:]),val("assistant_supervisor")),
          ..field(tr([Examinator:],[Examiner:]),val("examiner")))
      }
      v(20pt)
      grid(columns:(46mm,1fr),align:left+top,gutter:2pt,
        ..field(tr([Omfattning:],[Credits:]),val("credits")),
        ..field(tr([Nivå och fördjupning:],[Level:]),if val("level")!="" {val("level")}else if val("degree")=="master" {tr([Avancerad nivå],[Second cycle])}else{tr([Grundnivå],[First cycle])}),
        ..field(tr([Kurstitel:],[Course title:]),val("course")),
        ..field(tr([Kurskod:],[Course code:]),val("course_code")),
        ..field(tr([Program/utbildning:],[Programme/education:]),val("programme")),
        ..field(tr([Kursansvarig inst.:],[Course coordinating dept:]),val("coordinator")),
        ..field(tr([Utgivningsort:],[Place of publication:]),val("place")),
        ..field(tr([Utgivningsår:],[Year of publication:]),val("year")),
        ..field(tr([Omslagsbild:],[Cover picture:]),val("cover_picture")),
        ..field(tr([Upphovsrätt:],[Copyright:]),val("copyright")),
        ..field(tr([Serietitel:],[Title of series:]),val("series")),
        ..field(tr([Delnummer i serien:],[Part number:]),val("part_no")),
        ..field([ISSN:],val("issn")),
        ..field(tr([Nyckelord:],[Keywords:]),meta.keywords))
      v(1fr)
      strong(school)
      for k in ("school","department","unit") {if val(k)!="" {linebreak();val(k)}}
    }
    pagebreak(weak:true)
    let abs(k,l,keys)=if has(k) {
      set text(size:10pt,lang:if l {"sv"}else{"en"})
      set par(first-line-indent:0pt,leading:4pt,spacing:8pt)
      block(width:100%,above:0pt,below:6pt,text(font:sans,size:14pt,tr([Sammanfattning],[Abstract],l:l)))
      s(k)
      if keys not in (none,"",[],[ ]) {v(6pt);[#emph(tr([Nyckelord:],[Keywords:],l:l)) #keys]}
    }
    if has("abstract") or has("abstract-en") or has("abstract-sv") {
      if sv {
        if has("abstract"){abs("abstract",true,meta.keywords)}else{abs("abstract-sv",true,val("keys_sv"))}
        if has("abstract-en") {v(10pt);abs("abstract-en",false,val("keys_en"))}
      }else{
        if has("abstract"){abs("abstract",false,meta.keywords)}else{abs("abstract-en",false,val("keys_en"))}
        if has("abstract-sv") {v(10pt);abs("abstract-sv",true,val("keys_sv"))}
      }
      pagebreak(weak:true)
    }
    if has("acknowledgements") and named {
      block(width:100%,above:0pt,below:14pt,text(font:sans,size:20pt,tr([Förord],[Acknowledgements])))
      s("acknowledgements")
      pagebreak(weak:true)
    }
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {numbering("1.",..n)}
      else if n.len()<=3 {numbering("1.1",..n)}
      else {none}
    },supplement:tr([Avsnitt],[Section]))
    show heading:set text(font:serif,size:12pt,weight:"regular",style:"italic")
    show heading.where(level:1):set text(font:sans,size:20pt,style:"normal")
    show heading.where(level:2):set text(font:sans,size:16pt,style:"normal")
    show heading.where(level:3):set text(font:sans,size:14pt,style:"normal")
    show heading:set block(width:100%,above:16pt,below:4pt,sticky:true)
    show heading.where(level:1):set block(above:0pt,below:24pt)
    show heading.where(level:2):set block(above:32pt,below:8pt)
    show heading.where(level:3):set block(above:18pt,below:4pt)
    show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
    let head(t)=block(width:100%,above:0pt,below:24pt,text(font:sans,size:20pt,t))
    let toc-row(k,l)=context {
      let r=query(k).first(default:none)
      if r!=none {
        block(width:100%,above:0pt,below:4pt,[
          #link(r.location(),strong(l))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()
        ])
      }
    }
    context if query(heading.where(outlined:true)).len()>0 or has("bibliography") or has("appendix") {
      head(tr([Innehållsförteckning],[Table of contents]))
      set text(font:sans,size:10pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
      toc-row(<slu-lot>,tr([Tabellförteckning],[List of tables]))
      toc-row(<slu-lof>,tr([Figurförteckning],[List of figures]))
      toc-row(<slu-abbr>,tr([Förkortningar],[Abbreviations]))
      show outline.entry:set text(font:sans,size:10pt,weight:"regular")
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry:set block(above:0pt,below:4pt)
      outline(title:none,depth:3,indent:12pt)
      toc-row(<slu-ref>,tr([Referenser],[References]))
      toc-row(<slu-pop>,tr([Populärvetenskaplig sammanfattning],[Popular science summary]))
      toc-row(<slu-app>,tr([Bilagor],[Appendices]))
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+bottom,footer-descent:42%)
    context if query(figure.where(kind:table)).len()>0 {
      [#metadata(none) <slu-lot>]
      head(tr([Tabellförteckning],[List of tables]))
      set text(size:10pt)
      set par(first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()>0 {
      [#metadata(none) <slu-lof>]
      head(tr([Figurförteckning],[List of figures]))
      set text(size:10pt)
      set par(first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    if has("abbreviations") {
      [#metadata(none) <slu-abbr>]
      head(tr([Förkortningar],[Abbreviations]))
      set par(first-line-indent:0pt)
      s("abbreviations")
      pagebreak(weak:true)
    }
    set figure(numbering:"1",gap:7pt)
    set table(align:left+top)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    set figure.caption(position:bottom,separator:[. ])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:11pt,style:"italic")
    show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false,leading:1pt,spacing:0pt,first-line-indent:0pt)
    show:oni-figures.with(layout:p=>{
      if p.above {p.words;p.captions;v(7pt);p.body}
      else {p.body;v(4pt);p.captions}
      if p.note!=none {p.note}
      p.footnotes
    })
    set math.equation(numbering:"(1)")
    if has("body") {
      show heading.where(level:1):it=>{pagebreak(weak:true);it}
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      [#metadata(none) <slu-ref>]
      head(tr([Referenser],[References]))
      render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:8pt,hanging-indent:28.4pt)
    }
    if has("popular-summary") {
      pagebreak(weak:true)
      [#metadata(none) <slu-pop>]
      head(tr([Populärvetenskaplig sammanfattning],[Popular science summary]))
      s("popular-summary")
    }
    if has("appendix") {
      pagebreak(weak:true)
      [#metadata(none) <slu-app>]
      counter(heading).update(0)
      set heading(outlined:false,numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Bilaga],[Appendix]) #(n.first())]}
        else {numbering("1.1",..n)}
      },supplement:tr([Bilaga],[Appendix]))
      show heading.where(level:1):it=>{pagebreak(weak:true);it}
      s("appendix")
    }
    if named and names.len()>0 {
      pagebreak(weak:true)
      set page(numbering:none)
      set par(first-line-indent:0pt,spacing:12pt)
      block(width:100%,above:0pt,below:10pt,text(font:sans,size:14pt,tr([Publicering och arkivering],[Publishing and archiving])))
      tr([Godkända självständiga arbeten kan publiceras elektroniskt. Upphovsrätten tillhör författaren, som måste godkänna publiceringen. SLU behandlar personuppgifter såsom namn för att göra arbetet sökbart. Samtycke kan återkallas. Även utan samtycke arkiveras arbetet enligt arkivlagstiftningen. Läs SLU:s publiceringsavtal före godkännande.],[Approved student theses may be published electronically. Copyright remains with the author, who must approve publication. SLU processes personal data such as names to make the thesis searchable. Consent may be withdrawn. If consent is withheld, the work is still archived according to applicable legislation. Read SLU’s publication agreement before confirming.])
      link("https://libanswers.slu.se/faq/228318")[SLU]
      let mark(x)=box(width:10pt,height:10pt,baseline:1pt,stroke:.6pt,align(center+horizon,if x {[×]}else{[]}))
      for n in names {
        block(width:100%,above:6pt,below:6pt,[#mark(val("permission")=="yes") #tr([JA, jag],[YES, I]), #n, #tr([godkänner publicering enligt avtalet.],[agree to publication under the agreement.])])
      }
      block(width:100%,above:6pt,below:6pt,[#mark(val("permission")=="no") #tr([NEJ, jag/vi medger inte fulltextpublicering.],[NO, I/we do not permit full-text publication.])])
    }
  }
}
