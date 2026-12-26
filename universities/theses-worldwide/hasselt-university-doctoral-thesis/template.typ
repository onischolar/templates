#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("language", default: "en") == "nl" { "abstract-nl" } else { "abstract-en" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let nld=val("language")=="nl"
  let tr(d,e)=if nld {d}else{e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in ("",none))}else{()}
  let title=meta.at("title",default:"")
  let institution=val("institution")
  let tul=institution in ("tul","joint-tul")
  let joint=institution.starts-with("joint")
  let home=[Hasselt University]
  let body-only=val("output_mode")=="body"
  let font=("Verdana",)+latin-sans
  let sans=latin-sans
  let paper=(width:170mm,height:240mm,margin:20mm)
  let with-paper=("abstract","abstract-en","abstract-nl","declaration","acknowledgements","abbreviations","body","bibliography","appendix","ai-declaration").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {[Doctoral dissertation]}else{title},author:names)
  set page(..paper,numbering:none)
  set text(font:font,size:9pt,lang:if nld {"nl"}else{"en"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:false,leading:3.5pt,spacing:10pt,first-line-indent:0pt)
  let titlepage(outer:false)={
    let color=if outer {rgb("#e84935")}else{rgb("#999a9c")}
    let col-left=if tul or joint {57mm}else{52mm}
    page(width:170mm,height:240mm,margin:(left:col-left,right:9mm,top:14mm,bottom:13mm),numbering:none,
      background:align(top+left,rect(width:28mm,height:240mm,fill:color,stroke:none)),{
        set text(font:sans,size:9pt)
        set par(justify:false,leading:2pt,spacing:4pt,first-line-indent:0pt)
        align(right,text(size:10pt,fill:if outer {color}else{black},[#val("year") #if val("faculty")!="" {[| #val("faculty")]}]))
        block(width:100%,above:7pt,below:7pt,{
          text(size:13pt,weight:"bold")[Hasselt University]
          if tul {linebreak();text(size:10pt,weight:"bold")[Maastricht University]}
          if joint and val("partner")!="" {linebreak();text(size:10pt,val("partner"))}
        })
        if not outer and val("catalogue_id")!="" {
          place(left+top,dx:-(col-left - 4mm),dy:55mm,text(size:8pt,val("catalogue_id")))
        }
        v(1fr)
        if val("degree_name")!="" {
          if joint {
            [Doctoral dissertation submitted to obtain the degrees of Doctor of #val("degree_name") at #home #if val("partner")!="" {[and Doctor of #val("partner_degree") at #val("partner")]}, to be defended by]
          } else {[Doctoral dissertation submitted to obtain the degree of Doctor of #val("degree_name"), to be defended by]}
        }
        if names.len()>0 {v(7pt);text(size:15pt,fill:if outer {color}else{black},names.join(linebreak()))}
        v(1fr)
        text(size:14pt,fill:if outer {color}else{black})[DOCTORAL DISSERTATION]
        v(4pt)
        text(size:20pt,title)
        v(1fr)
        line(length:100%,stroke:1.8pt)
        v(8pt)
        if named {
          let rows=()
          if val("supervisor")!="" {rows+=([Promoter:],val("supervisor"))}
          if val("co_supervisor")!="" {rows+=([Co-promoters:],val("co_supervisor"))}
          if rows.len()>0 {grid(columns:(27mm,1fr),align:left+top,row-gutter:5pt,..rows.map(x=>text(size:8pt,x)))}
        }
        v(8pt)
      })
  }
  if not body-only {
    titlepage(outer:true)
    if with-paper {
      page(..paper,numbering:none,[])
      titlepage()
    }
  }else if not with-paper {
    text(size:16pt,weight:"bold",title)
  }
  if with-paper {
    set page(..paper,numbering:none)
    if not body-only {pagebreak(weak:true)}
    if named and (has("declaration") or val("integrity")!="" or val("embargo")!="") {
      if val("integrity")!="" {val("integrity")}
      if has("declaration") {s("declaration")}
      if val("embargo")!="" {v(14pt);val("embargo")}
      pagebreak(weak:true)
    }
    let head(t)=block(width:100%,above:0pt,below:15pt,text(size:16pt,weight:"bold",t))
    let front(k,t)=if has(k) {head(t);s(k);pagebreak(weak:true)}
    front("abstract",tr([Samenvatting],[Abstract]))
    front("abstract-nl",[Samenvatting])
    front("abstract-en",[Abstract])
    if named {front("acknowledgements",tr([Dankwoord],[Acknowledgements]))}
    let next()={
      [#metadata(none) <uh-recto-before>]
      pagebreak(weak:true,to:"odd")
      [#metadata(none) <uh-recto-after>]
    }
    let intentionally-blank()={
      let p=here().page()
      query(<uh-recto-before>).zip(query(<uh-recto-after>)).any(pair=>{
        let a=pair.first().location()
        let b=pair.last().location()
        (a.page() < p and p < b.page()) or (a.page()==p and p < b.page() and a.position().y <= 21mm)
      })
    }
    let folio(style)=context if not intentionally-blank(){align(center,counter(page).display(style))}
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"),footer-descent:50%)
    set heading(numbering:"1.1",supplement:tr([Paragraaf],[Section]))
    show heading:set text(size:9pt,weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:13pt)
    show heading.where(level:3):set text(size:11pt)
    show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
    show heading.where(level:1):set block(above:0pt,below:14pt)
    show heading:set par(justify:false,leading:3.5pt)
    context if query(heading.where(outlined:true)).len()>0 {
      head(tr([Inhoudsopgave],[Table of contents]))
      show outline.entry:set block(above:0pt,below:4pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:3,indent:11pt)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      head(tr([Lijst van figuren],[List of figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      head(tr([Lijst van tabellen],[List of tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Afkortingen],[Abbreviations]))
    set figure(gap:7pt,numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
    show figure.caption:set text(size:9pt)
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%)
    show figure:set block(above:10pt,below:12pt)
    show table.cell:set text(size:8pt)
    set table(align:left+top,inset:3pt)
    show footnote.entry:set text(size:8pt)
    set math.equation(numbering:"(1)")
    if has("body") or has("bibliography") or has("appendix") or (named and (val("ai_use") in ("yes","no") or has("ai-declaration"))) {
      next()
      counter(page).update(1)
      set page(numbering:"1",footer:folio("1"))
      if has("body") {
        show heading.where(level:1):it=>{next();it}
        s("body")
      }
      if has("bibliography") {
        next()
        heading(level:1,numbering:none,tr([Referenties],[References]))
        render-bib(s("bibliography"),size:9pt,leading:3.5pt,entry-spacing:5pt)
      }
      if has("appendix") {
        next()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1 {[#tr([Bijlage],[Appendix]) #numbering("A",..n)]}else{numbering("A.1",..n)}
        },supplement:tr([Bijlage],[Appendix]))
        show heading.where(level:1):it=>{next();it}
        s("appendix")
      }
      if named and (val("ai_use") in ("yes","no") or has("ai-declaration")) {
      next()
      head([Declaration of (Generative) AI Use in PhD Thesis])
      if has("ai-declaration") {
        s("ai-declaration")
      }else{
      strong[1. General declaration]
      let mark(x)=box(width:8pt,height:8pt,stroke:.5pt,baseline:1pt,align(center+horizon,if x {[×]}else{[]}))
      [#mark(val("ai_use")=="no") No substantive use of generative AI (basic language assistance only).]
      parbreak()
      [#mark(val("ai_use")=="yes") Substantive use of generative AI during research or writing.]
      if val("ai_use")=="yes" {
        v(8pt)
        strong[2. Detailed description of AI usage]
        set table(inset:4pt,align:left+top,stroke:.5pt)
        table(columns:(1fr,1fr,1fr),table.header([Research task],[AI system],[Use description]),
          [Ideation],[],[],[Literature research],[],[],[Methodology],[],[],[Data analysis],[],[],[Programming],[],[],[Visuals],[],[],[Interpretation],[],[],[Writing],[],[],[Other],[],[])
      }
      v(8pt)
      strong[3. Acknowledgement of responsibility]
      [I confirm that the thesis is my own original work, that external material is properly identified, and that I take responsibility for the accuracy and integrity of the thesis, including any use of generative AI.]
      v(20mm)
      grid(columns:(1fr,1fr),gutter:10mm,align:left+top,
        [#line(length:100%,stroke:.5pt)#linebreak() Signature],
        [#line(length:100%,stroke:.5pt)#linebreak() Date: #val("ai_date")])
      }
      }
    }
  }
}
