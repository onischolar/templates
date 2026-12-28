#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let who=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let degree-choice=m("degree",d:"Master of Science")
  let degree=if degree-choice=="Other master's degree"{m("other_degree")}else{degree-choice}
  let doctorate=degree-choice in ("Doctor of Education","Doctor of Public Health")
  let program=if has(m("program")){m("program")}else if degree-choice=="Doctor of Education"{"Educational Leadership"}else if degree-choice=="Doctor of Public Health"{"Public Health"}else{""}
  let ratio=if doctorate{2.0}else{float(m("line_spacing",d:"1.5"))}
  let lh=13.8pt*ratio
  let lead=lh - 12pt
  let single=1.8pt
  let family=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let year=m("graduation_year")
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let body=seq(s("body"))
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    p.words
    if p.above{
      block(width:100%,sticky:true,above:0pt,below:0pt,align(left,p.captions))
      v(7pt)
      block(width:100%,above:0pt,below:0pt,align(left,p.body))
    }else{
      align(center,p.body)
      block(width:100%,above:5pt,align(left,p.captions))
    }
    if p.note!=none{block(above:5pt,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:if has(m("title")){m("title")}else{"Thesis"},author:if has(who){(who,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(left:1.25in,right:1in,y:1in),numbering:none,header:none,footer:none,footer-descent:20pt)
  set text(font:family,size:12pt,fill:black,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  let fresh()=pagebreak(weak:true)
  let major-start()={fresh();v(1in)}
  let folio(style)=context align(center,counter(page).display(style))
  let single-text(c)={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    c
  }
  let divider()=align(center,line(length:1.25in,stroke:.6pt))
  {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
    if doctorate{
      v(42pt)
      align(center,{
        if has(m("title")){m("title")}
        if has(who){v(84pt);[by];linebreak();who;linebreak()}
        [A dissertation submitted to the faculty of]
        linebreak()
        [San Diego State University]
        linebreak()
        [In partial fulfillment of the requirements for the degree]
        if has(degree){linebreak();degree}
        if has(program){linebreak();[in];linebreak();program}
        if has(private("defense_date")){linebreak();private("defense_date")}
      })
    }else{
      v(56pt)
      align(center,{
        if has(m("title")){pad(x:26pt,strong(upper(m("title"))))}
        v(1fr)
        divider()
        v(12pt)
        [A Thesis]
        linebreak()
        [Presented to the]
        linebreak()
        [Faculty of]
        linebreak()
        [San Diego State University]
        v(1fr)
        divider()
        v(12pt)
        [In Partial Fulfillment]
        linebreak()
        [of the Requirements for the Degree]
        if has(degree){linebreak();degree}
        if has(program){linebreak();m("degree_preposition",d:"in");linebreak();program}
        v(1fr)
        divider()
        v(12pt)
        if has(who){[by];linebreak();who;linebreak()}
        if has(m("term")) or has(year){[Term Completed: #m("term") #year]}
      })
      v(20pt)
    }
  }
  let names=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let chair=private("committee_chair")
  let chair-dept=private("chair_department")
  let signature(n,dept,chair:false)=if has(n){
    block(width:100%,breakable:false,{
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      align(center,line(length:3.75in,stroke:.6pt))
      align(center,[#n#if chair{[, Chair]}])
      if has(dept){align(center,dept)}
    })
  }
  let committee-page()={
    fresh()
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
    align(center,{
      strong([SAN DIEGO STATE UNIVERSITY])
      v(24pt)
      [The Undersigned Faculty Committee Approves the]
      linebreak()
      if doctorate{
        [Dissertation of]
        linebreak()
        [Dr. #who]
      }else{
        [Thesis of #who:]
      }
      v(24pt)
      if has(m("title")){pad(x:27pt,m("title"))}
      if has(chair){
        v(12pt)
        signature(chair,chair-dept,chair:true)
      }
      for member in names{
        let fields=member.split(regex("\\s*\\|\\s*"))
        v(26pt)
        signature(fields.first(),fields.at(1,default:""))
      }
      v(12pt)
      align(center,line(length:2.5in,stroke:.6pt))
      align(center,single-text([Approval Date#if has(private("approval_date")){[: #private("approval_date")]}]))
    })
  }
  let full=has(who) or ("abstract","body","bibliography","appendix","dedication","epigraph","acknowledgements","preface","abbreviations","acronyms","symbols").any(k=>has(s(k)))
  let major-title(c,listed:true,kind:[Preliminary])={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:kind)
    show heading:set text(size:if doctorate{12pt}else{14pt},weight:if doctorate{"regular"}else{"bold"})
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:it=>align(center,upper(it.body))
    heading(c)
  }
  if full{
    if named and has(who){committee-page()}
    set page(numbering:"i",header:none,footer:folio("i"))
    fresh()
    if named and has(who){
      counter(page).update(3)
      align(center,{
        set par(first-line-indent:0pt,leading:if doctorate{15.6pt}else{8.7pt},spacing:if doctorate{15.6pt}else{8.7pt},justify:false)
        [Copyright © #year]
        linebreak()
        [by]
        linebreak()
        who
        if not doctorate{linebreak();[All Rights Reserved]}
      })
      fresh()
    }
    if named and has(s("dedication")){
      if doctorate{
        align(center,single-text(s("dedication")))
      }else{
        major-start()
        major-title([Dedication],listed:false)
        s("dedication")
      }
      fresh()
    }
    if has(s("epigraph")){align(center,s("epigraph"));fresh()}
    if has(s("abstract")){
      major-start()
      major-title(if doctorate{[Abstract]}else{[Abstract of the Thesis]})
      if not doctorate{
        align(center,{
          set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
          if has(m("title")){m("title");linebreak()}
          if has(who){[by];linebreak();who;linebreak()}
          if has(degree){[#degree#if has(program){[ #m("degree_preposition",d:"in") #program]}];linebreak()}
          [San Diego State University#if has(year){[, #year]}]
        })
        v(6pt)
      }
      {
        set par(first-line-indent:if doctorate{0pt}else{(amount:.5in,all:true)},leading:single,spacing:if doctorate{8pt}else{single},justify:false)
        s("abstract")
        if doctorate and m("keywords_list",d:()).len()>0{parbreak();[_Keywords:_ #m("keywords_list",d:()).join(", ")]}
      }
      fresh()
    }
    let toc=body.any(x=>x!=none and x.func() in (heading,figure)) or ("abstract","bibliography","appendix","acknowledgements","preface","abbreviations","acronyms","symbols").any(k=>has(s(k)))
    if toc{
      major-start()
      major-title([Table of Contents],listed:false)
      {
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        align(right,[PAGE])
        show outline.entry:it=>{
          let h=it.element
          if h.supplement==[Chapter] and h.level==1{
            let n=counter(heading).at(h.location()).first()
            link(h.location(),it.indented([#n.],[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
          }else if h.supplement==[Appendix] and h.level==1{
            link(h.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
          }else if h.body==[Abstract of the Thesis]{
            link(h.location(),it.indented(it.prefix(),[ABSTRACT #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
          }else if h.supplement in ([Preliminary],[End matter]){
            link(h.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
          }else{it}
        }
        context{
          let pre=heading.where(outlined:true,supplement:[Preliminary])
          let chapters=selector(heading.where(outlined:true,supplement:[Chapter])).or(heading.where(outlined:true,supplement:[Section]))
          let end=heading.where(outlined:true,supplement:[End matter])
          let apps=selector(heading.where(outlined:true,supplement:[Appendix])).or(heading.where(outlined:true,supplement:[Appendix section]))
          if query(pre).len()>0{outline(title:none,target:pre,indent:.25in)}
          if query(chapters).len()>0{
            block(above:8pt,below:3pt,[CHAPTER])
            outline(title:none,target:chapters,indent:.25in)
          }
          if query(end).len()>0{outline(title:none,target:end,indent:.25in)}
          if query(apps).len()>0{
            block(above:8pt,below:3pt,[APPENDIX])
            outline(title:none,target:apps,indent:.25in)
          }
        }
      }
      fresh()
    }
    context{
      for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
        if query(figure.where(kind:kind,outlined:true)).len()>1{
          major-start()
          major-title(label)
          {
            set par(first-line-indent:0pt,leading:single,spacing:single)
            align(right,[PAGE])
            show outline.entry:it=>link(it.element.location(),it.indented([#it.prefix().],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
            outline(title:none,target:figure.where(kind:kind,outlined:true))
          }
          fresh()
        }
      }
    }
    for (k,label) in (("abbreviations",[List of Abbreviations]),("acronyms",[List of Acronyms]),("symbols",[List of Symbols])){
      if has(s(k)){major-start();major-title(label);single-text(s(k));fresh()}
    }
    if has(s("preface")){major-start();major-title([Preface]);s("preface");fresh()}
    let ack-late=not doctorate and m("biology_acknowledgements",d:false)
    if named and not ack-late and has(s("acknowledgements")){
      major-start()
      major-title(if doctorate{[Acknowledgments]}else{[Acknowledgements]})
      s("acknowledgements")
      fresh()
    }
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    fresh()
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:image):set figure.caption(position:if doctorate{top}else{bottom})
    show figure.caption:c=>block(width:100%,sticky:c.kind==table or doctorate,{
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      set text(size:12pt)
      let num=if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering)]}
      if doctorate{strong(num);linebreak();emph(c.body)}else{strong([#num. #c.body])}
    })
    set table(inset:(x:5pt,y:4pt),align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:10pt)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show list:set par(leading:single,spacing:single)
    show enum:set par(leading:single,spacing:single)
    set heading(numbering:none,outlined:true,supplement:[Section])
    counter(heading).update(0)
    if has(s("body")){
      show heading.where(level:1):h=>{
        major-start()
        let num=counter(heading).at(h.location()).first()
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
          set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
          if doctorate{text(size:12pt,weight:"regular",[CHAPTER #num—#upper(h.body)])}else{
            text(size:14pt,weight:"bold",[CHAPTER #num])
            linebreak()
            text(size:14pt,weight:"bold",upper(h.body))
          }
        }))
      }
      show heading.where(level:2):set text(weight:"bold",size:if doctorate{12pt}else{14pt})
      show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show heading.where(level:2):set block(above:lead+lh/2,below:lead,sticky:true)
      show heading.where(level:2):set align(center)
      show heading.where(level:3):set text(weight:"bold",size:12pt)
      show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show heading.where(level:3):set block(above:lead+lh/2,below:lead,sticky:true)
      show heading.where(level:3):set align(left)
      show heading.where(level:4):set text(weight:"bold",style:"italic",size:12pt)
      show heading.where(level:4):set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show heading.where(level:4):set block(above:lead+lh/2,below:lead,sticky:true)
      show heading.where(level:4):set align(left)
      let styled={
        for x in body{
          if x!=none and lev(x)==1{
            set heading(numbering:"1",supplement:[Chapter])
            x
          }else{x}
        }
      }
      if not body.any(x=>x!=none and lev(x)==1){v(1in)}
      if doctorate{
        show heading.where(level:5):it=>strong[#it.body. ]
        show heading.where(level:6):it=>strong(emph[#it.body. ])
        oni-run-in-headings(styled,levels:(5,6))
      }else{
        show heading.where(level:5):set text(weight:"bold",size:12pt)
        show heading.where(level:5):set block(above:lead+lh/2,below:lead,sticky:true)
        show heading.where(level:6):set text(weight:"regular",style:"italic",size:12pt)
        show heading.where(level:6):set block(above:lead+lh/2,below:lead,sticky:true)
        styled
      }
    }
    if named and ack-late and has(s("acknowledgements")){
      major-start()
      major-title([Acknowledgements],kind:[End matter])
      s("acknowledgements")
    }
    if has(s("bibliography")){
      major-start()
      major-title([References],kind:[End matter])
      render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      let app=seq(s("appendix"))
      let count=app.filter(x=>x!=none and lev(x)==1).len()
      counter(heading).update(0)
      set heading(supplement:[Appendix section],outlined:true)
      show heading.where(level:1):it=>{
        major-start()
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
          set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
          text(weight:if doctorate{"regular"}else{"bold"},size:if doctorate{12pt}else{14pt},[APPENDIX#if count>1{[ #numbering("A",counter(heading).at(it.location()).first())]}])
          linebreak()
          text(size:if doctorate{12pt}else{14pt},weight:if doctorate{"regular"}else{"bold"},if doctorate{it.body}else{upper(it.body)})
        }))
      }
      for x in app{
        if x!=none and lev(x)==1{
          set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
          x
        }else{x}
      }
    }
  }
}
