#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let value(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let doctoral=value("degree_type")!="masters"
  let degree=if filled(value("degree")){value("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Science"}
  let typ=if doctoral{"Dissertation"}else{"Thesis"}
  let institution=[The College of William and Mary in Virginia]
  let aff=if value("college")=="cdsp"{[College of William & Mary]}else{institution}
  let font=("Arial",)+latin-sans
  let body-size=int(value("body_size",d:"12"))*1pt
  let body-leading=1.3*body-size
  let single=1.8pt
  let full=("approval-signed","compliance-signed","abstract","acknowledgements","dedication","introduction","body","conclusion","appendix","notes","bibliography","vita").any(has)
  let body-present=("introduction","body","conclusion","appendix","notes","bibliography","vita").any(has)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let next()=pagebreak(weak:true)
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:font,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  {
    set block(above:0pt,below:0pt)
    let region(h,c)=context block(width:100%,height:calc.max(h,measure(c,width:468pt).height),align(center,c))
    if full or filled(author){
      v(68pt)
      region(94pt,meta.title)
      region(28pt,author)
      region(61pt,value("hometown"))
      region(89pt,{
        set par(leading:10.9pt,spacing:10.9pt)
        for d in value("prior_degrees").split("\n").filter(filled){d;parbreak()}
      })
      region(132pt,[
        A #typ presented to the Graduate Faculty of
        #linebreak()
        #institution in Candidacy for the Degree of
        #linebreak()
        #degree
      ])
      region(84pt,value("department"))
      align(center,[#institution#linebreak()#value("conferral")])
    }else if filled(meta.title){align(center,meta.title)}
  }
  if full{
    next()
    {
      v(1fr)
      if filled(author){
        align(center,{
          [© Copyright by #author#if filled(value("conferral")){[, #value("conferral")]}]
          if filled(value("license")){parbreak();value("license")}
        })
      }
      v(70pt)
    }
    next()
    let signed-image(c,alt)={
      show figure:set figure(numbering:none,outlined:false)
      show figure:set block(above:0pt,below:0pt)
      show figure.caption:_=>none
      show image:set image(width:8.5in,height:11in,fit:"contain",alt:alt)
      align(center+horizon,c)
    }
    if not meta.is_blind and has("approval-signed"){
      page(paper:"us-letter",margin:0pt,header:none,footer:none,numbering:none,signed-image(slot("approval-signed"),"Signed thesis or dissertation approval page"))
    }else{
      let sigline()=line(length:263pt,stroke:.5pt)
      let signer(s,role:none)=block(width:100%,breakable:false,align(center,{
        set text(size:10pt)
        set par(leading:1.5pt,spacing:1.5pt)
        let fields=s.split("|").map(str.trim)
        sigline()
        v(3pt)
        if role!=none{role;linebreak()}
        fields.first()
        linebreak()
        if fields.len()>1 and filled(fields.at(1)){fields.at(1)}else{aff}
      }))
      align(center,{
        text(size:14pt)[APPROVAL PAGE]
        v(47pt)
        [This #typ is submitted in partial fulfillment of]
        linebreak()
        [the requirements for the degree of]
        v(29pt)
        degree
        v(37.8pt)
        if filled(author){
          sigline()
          v(3pt)
          text(size:10pt,author)
        }
        v(41pt)
        [Approved by the Committee#if filled(value("approval_date")){[, #value("approval_date")]}]
        if not meta.is_blind{
          if filled(value("chair")){v(38pt);signer(value("chair"),role:[Committee Chair or Co-Chair])}
          if filled(value("cochair")){v(28pt);signer(value("cochair"),role:[Co-Chair])}
          for m in value("committee").split("\n").filter(filled){v(38pt);signer(m)}
        }
      })
      next()
    }
    if not meta.is_blind and has("compliance-signed"){
      page(paper:"us-letter",margin:0pt,header:none,footer:none,numbering:none,signed-image(slot("compliance-signed"),"Research compliance approval page"))
    }else if ("compliance_committee","compliance_protocol","compliance_date").any(k=>filled(value(k))){
      v(29pt)
      align(center,text(size:14pt)[COMPLIANCE PAGE])
      v(52pt)
      pad(left:50pt,{
        [Research approved by]
        for c in value("compliance_committee").split("\n").filter(filled){
          v(29pt)
          pad(left:68pt,underline(c))
        }
        v(42pt)
        [Protocol number(s):]
        parbreak()
        value("compliance_protocol")
        v(59pt)
        [Date(s) of approval:]
        parbreak()
        value("compliance_date")
      })
      next()
    }
    if has("abstract"){
      align(center,text(size:14pt)[ABSTRACT])
      v(2pt)
      {
        set par(leading:single,spacing:15.6pt,first-line-indent:0pt)
        slot("abstract")
      }
      next()
    }
    set page(numbering:"i",footer:context align(center,text(size:11pt,counter(page).display("i"))),footer-descent:8.8pt)
    counter(page).update(1)
    next()
    show heading:set text(size:14pt,weight:"regular")
    show heading:set par(leading:single,spacing:single,first-line-indent:0pt)
    show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
    show heading.where(level:1):set align(center)
    let front(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,supplement:none,c)
    let toc-entry(it)={
      let e=it.element
      let chapter=it.level==1 and e.supplement==[Chapter]
      let app=it.level==1 and e.supplement==[Appendix]
      let label=if chapter{[Chapter #it.prefix().]}else if app{[Appendix#if e.numbering!=none{[ #it.prefix()]}]}else if e.body==[ACKNOWLEDGEMENTS]{[Acknowledgements]}else if e.body==[LIST OF TABLES]{[List of Tables]}else if e.body==[LIST OF FIGURES]{[List of Figures]}else{it.body()}
      block(width:414pt,above:13.8pt,below:single,link(e.location(),grid(columns:(if chapter or app{72pt}else{1fr},if chapter or app{1fr}else{0pt},28pt),column-gutter:0pt,align:(left+top,left+top,right+bottom),label,if chapter or app{it.body()}else{[]},it.page())))
    }
    if body-present{
      front([TABLE OF CONTENTS],listed:false)
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        show outline.entry:it=>toc-entry(it)
        outline(title:none,target:heading.where(outlined:true),depth:1)
      }
      next()
    }
    if not meta.is_blind and has("acknowledgements"){
      front([ACKNOWLEDGEMENTS])
      v(10pt)
      {
        set par(leading:single,spacing:15.6pt,first-line-indent:0pt)
        slot("acknowledgements")
      }
      next()
    }
    if not meta.is_blind and has("dedication"){
      let dedication-heading=heading(level:1,numbering:none,outlined:true,bookmarked:true,supplement:none)[Dedication]
      show heading.where(level:1):it=>none
      dedication-heading
      v(26pt)
      align(center,slot("dedication"))
      next()
    }
    let list-page(title,sel,offset:0pt)={
      front(title)
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:it=>block(width:414pt,above:12pt,below:single,link(it.element.location(),pad(left:offset,grid(columns:(18pt,1fr,27pt),column-gutter:0pt,align:(left+top,left+top,right+bottom),[#context numbering(it.element.numbering,..counter(figure.where(kind:it.element.kind)).at(it.element.location())).],it.body(),it.page()))))
      outline(title:none,target:sel)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([LIST OF TABLES],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([LIST OF FIGURES],figure.where(kind:image,outlined:true),offset:18pt)}
    if body-present{
      let top-folio=value("folio")=="top"
      set page(margin:(left:1.5in,right:1in,top:if top-folio{1.25in}else{1in},bottom:if top-folio{1in}else{1.25in}),
        numbering:"1",header:if top-folio{context align(right,text(size:body-size,counter(page).display("1")))}else{none},footer:if top-folio{none}else{context align(center,move(dx:-18pt,text(size:body-size,counter(page).display("1"))))},header-ascent:18pt,footer-descent:6pt)
      counter(page).update(1)
      next()
      set text(size:body-size)
      set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:36pt,all:true),justify:false)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading:set text(size:body-size,weight:"bold")
      show heading:set par(leading:body-leading,spacing:body-leading,first-line-indent:0pt)
      show heading:set block(sticky:true,above:body-leading+body-size*.5,below:body-leading)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:body-leading,sticky:true,align(center,[Chapter #context counter(heading).at(it.location()).first(). #it.body]))
      show heading.where(level:2):set align(left)
      show heading.where(level:3):set text(style:"italic")
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(numbering:"1",gap:6pt)
      set figure.caption(separator:[. ])
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:body-leading,below:body-leading)
      show:oni-figures.with(layout:f=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if f.above{
          f.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,f.captions))
          v(4pt)
          f.body
        }else{
          f.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(center,f.captions))
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:body-leading,below:body-leading)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      let started=state("wm-started",false)
      let chapter()=context{
        if started.get(){next()}
        started.update(true)
      }
      let content(c)=for item in seq(c){if major(item){chapter()};item}
      for (k,label) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,label)}
          content(slot(k))
        }
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        let count=seq(slot("appendix")).filter(major).len()
        set heading(numbering:if count>1{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:body-leading,sticky:true,align(center,[Appendix#if count>1{[ #context counter(heading).display("A")]}: #it.body]))
        if count==0{heading(level:1)[Supplementary material]}
        content(slot("appendix"))
        next()
      }
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:body-leading,sticky:true,align(center,it.body))
      if has("notes"){
        front([Notes])
        set par(leading:single,spacing:15.6pt,first-line-indent:0pt)
        slot("notes")
        next()
      }
      if has("bibliography"){
        next()
        front([Bibliography])
        render-bib(slot("bibliography"),size:body-size,leading:single,entry-spacing:body-leading,hanging-indent:36pt)
        next()
      }
      if not meta.is_blind and has("vita"){
        front([Vita])
        set par(leading:single,spacing:15.6pt,first-line-indent:0pt)
        slot("vita")
      }
    }
  }
}
