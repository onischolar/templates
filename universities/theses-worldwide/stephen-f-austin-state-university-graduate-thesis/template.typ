#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let sz=12pt
  let pitch=27.6pt
  let gap=pitch - sz
  let work=("body","abstract","dedication","acknowledgements","preface","introduction","appendix","bibliography","bib_manual","vita","abbreviations","glossary").any(k=>has(at(k)))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:31.2pt,below:gap,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.caption:c=>context{
    if c.kind in (table,image){
      block(width:100%,sticky:c.kind==table,align(left,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        strong([#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}])
        linebreak()
        c.body
      }))
    }else{c}
  }

  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:(amount:.5in,all:true),leading:2pt,spacing:4pt)
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let named=not meta.is_blind
  let person(k)=if named{get(k)}else{""}
  let appendix(app)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      next()
      metadata("primary")
      v(36pt)
      block(width:100%,above:0pt,below:gap,sticky:true,align(center,{
        [APPENDIX #context numbering("A",counter(heading).at(h.location()).first())]
        parbreak()
        h.body
      }))
    }
    if not nodes(app).any(root){heading(level:1,[Supplementary material])}
    app
  }
  let phd=get("document_kind")=="dissertation"
  let font=if get("typeface")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set text(font:font)
  let margins=(left:1.5in,right:1in,top:1.5in,bottom:1.5in)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  let front(t,b,listed:true)={
    next()
    metadata("primary")
    v(36pt)
    show heading:set block(width:100%,above:0pt,below:gap,sticky:true)
    heading(level:1,numbering:none,outlined:listed,upper(t))
    b
  }
  let cover()={
    set page(margin:(left:1in,right:1in,top:1.1in,bottom:1in))
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    align(center,block(width:100%,{
      meta.title
      v(5*14pt)
      if has(name){[By];v(3*14pt);[#upper(name)#if has(person("prior_degree")){[, #person("prior_degree")]}]}
      v(90pt)
      {
        set par(leading:gap,spacing:gap,first-line-indent:0pt)
        [Presented to the Faculty of the Graduate School of]
        parbreak()
        [Stephen F. Austin State University]
        parbreak()
        [In Partial Fulfillment]
        parbreak()
        [of the Requirements]
        v(pitch)
        [For the Degree of]
        if has(get("degree")){parbreak();get("degree")}
      }
      v(1fr)
      [STEPHEN F. AUSTIN STATE UNIVERSITY]
      if has(get("date")){v(26pt);get("date")}
    }))
  }
  if work{pagebreak()}
  cover()
  if work{
    next()
    // Form B is an independent signature sheet; no printed folio.
    set page(margin:(left:1.5in,right:1in,top:1.1in,bottom:1in),numbering:none)
    {
      set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
      align(center,block(width:100%,meta.title))
      v(35pt)
      if has(name){align(center,[By]);v(35pt);align(center,[#upper(name)#if has(person("prior_degree")){[, #person("prior_degree")]}])}
      v(40pt)
      let sig(n,role)=block(width:100%,{
        v(21pt)
        line(length:100%,stroke:.5pt)
        if has(n){n;parbreak()}
        role
      })
      if named{
        align(right,block(width:55%,align(left,{
          [APPROVED:]
          sig(person("advisor"),if phd{[Dissertation Chair]}else{[Thesis Director]})
          let names=person("committee").split(";").map(str.trim).filter(has)
          for i in range(calc.max(3,names.len())){
            sig(names.at(i,default:""),[Committee Member])
          }
        })))
        v(60pt)
        block(width:65%,sig(person("graduate_dean"),[Dean of Research and Graduate Studies]))
      }
    }
    next()
    set page(margin:margins,numbering:"i",footer:context align(center,move(dx:-18pt,counter(page).display("i"))),footer-descent:24pt)
    counter(page).update(3)
    if named and has(at("dedication")){front([DEDICATION],at("dedication"))}
    if has(at("abstract")){
      front([ABSTRACT],{
        if named and has(name){
          block(width:100%,above:0pt,below:gap,{
            set par(first-line-indent:0pt,leading:gap,spacing:gap)
            (name,emph(meta.title),get("degree"),get("date")).filter(has).join([. ])
          })
        }
        at("abstract")
        if meta.keywords_list.len()>0{parbreak();[KEY WORDS: #meta.keywords_list.join(", ")]}
      })
    }
    if has(at("preface")){front([PREFACE],at("preface"))}
    if named and has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt,leading:3pt,spacing:8pt)
        show outline.entry.where(level:1):set block(above:8pt,below:0pt)
        outline(title:none,depth:5,indent:.3in)
      })
    }
    for (t,k) in (([LIST OF FIGURES],image),([LIST OF TABLES],table)){
      context if query(figure.where(kind:k)).len()>0{front(t,{
        set par(first-line-indent:0pt,leading:3pt,spacing:8pt)
        outline(title:none,target:figure.where(kind:k))
      })}
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    next()
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,move(dx:-18pt,counter(page).display("1"))),footer-descent:24pt)
    // Repeated footer marker at the bottom of each non-final table fragment.
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p==none or p.body.func()!=table or f.caption==none{return f}
      let t=p.body
      let children=t.children
      let cols=t.columns.len()
      let fields=t.fields()
      let _=fields.remove("children")
      let marker=("sfa-table-end",f.location())
      let mark=block(height:0pt,metadata(marker))
      let continuation=context{
        let ends=query(metadata.where(value:marker))
        if ends.len() > 0 and here().page() < ends.first().location().page(){
          block(width:100%,above:0pt,below:0pt,inset:(top:2pt,bottom:8pt),align(right,[(continued)]))
        }
      }
      let ruled=if children.any(x=>x.func()==table.footer){t}else{
        table(..fields,..children,table.cell(colspan:cols,stroke:none,inset:0pt,mark),
          table.footer(repeat:true,table.cell(colspan:cols,stroke:none,inset:0pt,continuation)))
      }
      block(width:100%,breakable:true,{
        if p.above{p.captions;v(f.gap,weak:true)}
        align(center,ruled)
        if not p.above{v(f.gap,weak:true);p.captions}
        if p.note!=none{p.note}
        p.footnotes
      })
    }
    {
      set heading(numbering:"I.1",outlined:true,supplement:[Chapter])
      counter(heading).update(0)
      show heading.where(level:1):h=>{
        next()
        metadata("primary")
        v(36pt)
        block(width:100%,above:0pt,below:gap,sticky:true,align(center,{
          [CHAPTER #context numbering("I",counter(heading).at(h.location()).first())]
          parbreak()
          h.body
        }))
      }
      show heading.where(level:2):set heading(numbering:none,supplement:[Section])
      show heading.where(level:3):set heading(numbering:none,supplement:[Section])
      show heading.where(level:4):set heading(numbering:none,supplement:[Section])
      show heading.where(level:5):set heading(numbering:none,supplement:[Section])
      if has(at("introduction")){front([INTRODUCTION],at("introduction"))}
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front(if has(get("reference_title")){get("reference_title")}else{[REFERENCES]},{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:gap,entry-spacing:gap)}else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      set par(leading:2pt,spacing:2pt)
      appendix(at("appendix"))
    }
    if named and (has(at("vita")) or has(get("style_manual"))){
      front([VITA],{
        at("vita")
        if has(get("style_manual")){v(1fr);[Style manual: #get("style_manual")]}
        if has(person("typist")){parbreak();[This #if phd{[dissertation]}else{[thesis]} was typed by #person("typist")]}
      })
    }
  }
}
