#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none {d}else{x}}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind",d:false)
  let names=if blind {()}else{m("authors",d:()).map(a=>a.name)}
  let author=names.join(", ")
  let title=m("title")
  let form=m("kind",d:"dissertation")
  let degree=if m("degree")!="" {m("degree")}else if form=="thesis" {"Master of Science"}else{"Doctor of Philosophy"}
  let major=m("major")
  let adv=if blind{""}else{m("advisor")}
  let co=if blind{""}else{m("coadvisor")}
  let exam=m("exam_date")
  let pitch=if m("spacing")=="double"{27.6pt}else{20.7pt}
  let gap=pitch - 12pt
  let margins=(left:if m("binding",d:false){108pt}else{72pt},right:72pt,top:72pt,bottom:72pt)
  let flip()=pagebreak(weak:true)
  let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);c}
  let flat(c)={set par(first-line-indent:0pt);c}
  let row(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
  let h1(c,listed:false)=align(center,heading(level:1,numbering:none,outlined:listed,c))
  let rule()=block(height:0pt,above:0pt,below:0pt,pdf.artifact(line(length:262pt,stroke:.5pt)))
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:1.8pt)
  show heading:set block(above:gap,below:gap,sticky:true)
  show link:set text(fill:black)
  {
    show heading:set text(size:14pt)
    h1([AN ABSTRACT OF THE #upper(form) OF])
  }
  single([#if not blind and author not in (none, "") {underline(author);[ ]}for the degree of #underline(degree)#if major!="" {[ in #underline(major)]}#if exam!="" {[ presented on #underline(exam)]}.])
  v(15.6pt)
  single([Title: #underline(title).])
  if not blind and (adv!="" or co!="") {
    v(33pt);single([Abstract approved:])
    for name in (adv,co).filter(x=>x!=""){v(8.7pt);rule();v(11pt);pad(left:27pt,single(name))}
  }
  v(18pt);s("abstract");flip()
  if not blind and m("license")!="" {
    v(68.2pt);row([©Copyright by #author]);v(1.8pt);row(exam);v(1.8pt);row(m("license"));flip()
  }
  row(title);v(29.4pt);row([by]);v(1.8pt);row(author)
  v(1fr)
  row([A #upper(form)]);v(29.4pt);row([submitted to]);v(29.4pt);row([Oregon State University])
  v(1.05fr)
  row([in partial fulfillment of\ the requirements for the\ degree of]);v(29.4pt);row(degree)
  v(.85fr)
  row([Presented #exam\ Commencement June #m("commencement_year")])
  v(80pt);flip()
  single([#underline(degree) #form#if author not in (none, "") {[ of #underline(author)]}#if exam!="" {[ presented on #underline(exam)]}])
  v(40pt)
  single([APPROVED:])
  let blank-approval(c)={
    v(35pt);rule();v(11pt);single(c)
  }
  if not blind {
    if adv!="" or co!="" {blank-approval([#if co!="" {[Co-major Professor]}else{[Major Professor]}#if major!="" {[, representing #major]}])}
    if co!="" {blank-approval([Co-major Professor#if major!="" {[, representing #major]}])}
    if m("school_officer")!="" {blank-approval(m("school_officer"))}
  }
  blank-approval([Dean of Graduate Education])
  if not blind and author not in (none, "") {
    v(37pt)
    single([I understand that my #form will become part of the permanent collection of Oregon State University libraries. My signature below authorizes release of my #form to any reader upon request.])
    v(35pt);rule();v(11pt);row([#author, Author])
  }
  flip()
  let first-body=<osu-body>
  let front-part=<osu-front-part>
  let title14(c)={
    show heading:set text(size:14pt)
    h1(c)
  }
  let page-col(x,col)=box(width:100%,{[#x#box(width:1fr)#underline(col)]})
  set page(header:context {
    let p=here().page()
    let body=query(first-body).first(default:none)
    if body!=none and p>=body.location().page() {align(right,move(dy:9.4pt,str(p - body.location().page() + 1)))}
    else {
      let mark=query(front-part).filter(x=>x.location().page()<=p).last(default:none)
      if mark!=none and mark.location().page() < p and mark.value.repeat {
        align(center, single([#text(size:14pt,[#mark.value.title (Continued)])\ #page-col(mark.value.col,[Page])]))
      }
    }
  },header-ascent:23pt)
  let front(t,c,col:none)={
    if col==none {title14(t);c;flip()}
    else {
      let name=label("osu-contents-"+t.text)
      page(paper:"us-letter",margin:margins+(top:125.1pt,),numbering:none,header-ascent:13.8pt,
        header:context{
          if here().page() > locate(name).page() {
            block(above:0pt,below:0pt,{
              row(text(size:14pt,[#t (Continued)]))
              v(12.4pt)
              flat(page-col(col,[Page]))
            })
          }
        },
        {
          [#metadata(none)#name]
          place(top+left,dy:-53.1pt,block(width:100%,above:0pt,below:0pt,{
            title14(t)
            v(0pt,weak:false)
            flat(page-col(col,[Page]))
          }))
          c
        })
    }
  }
  if not blind and s("acknowledgements")!=[]{front([ACKNOWLEDGEMENTS],s("acknowledgements"))}
  let app-heading=heading.where(supplement:[Appendix])
  let outline-lines(sel, depth:5, main:false)={
    show outline.entry:it=>context {
      if not (main and it.element.supplement==[Appendix] and query(app-heading).len()>5) {block(width:100%,above:0pt,below:12pt,breakable:false,single(it))}
    }
    outline(title:none,target:sel,depth:depth,indent:18pt)
  }
  front([TABLE OF CONTENTS],outline-lines(heading.where(outlined:true),main:true),col:[])
  let in-appendix=state("osu-appendix",false)
  let listing(n,k,col,ap:false)=context{
    let fs=figure.where(kind:k)
    let found=query(fs).filter(f=>f.outlined and in-appendix.at(f.location())==ap)
    if found.len() >= (if ap {2} else {1}) {
      front(n,{
        for f in found {
          block(width:100%,above:0pt,below:12pt,breakable:false,single(link(f.location(),[
            #numbering(f.numbering,..counter(fs).at(f.location())) #h(9pt) #f.caption.body
            #box(width:1fr,repeat[.]) #counter(page).at(f.location()).first()
          ])))
        }
      },col:underline(col))
    }
  }
  listing([LIST OF FIGURES],image,[Figure])
  listing([LIST OF TABLES],table,[Table])
  context {
    if query(app-heading).len()>5 {front([LIST OF APPENDICES],outline-lines(app-heading),col:underline([Appendix]))}
  }
  listing([LIST OF APPENDIX FIGURES],image,[Figure],ap:true)
  listing([LIST OF APPENDIX TABLES],table,[Table],ap:true)
  if not blind and s("dedication")!=[]{front([DEDICATION],s("dedication"))}
  if s("preface")!=[]{front([PREFACE],s("preface"))}
  set page(margin:margins+(top:86.4pt,),numbering:"1")
  counter(page).update(1)
  [#metadata(none) #first-body]
  set par(first-line-indent:(amount:36pt,all:true))
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):f=>context{
    if f.placement==none {block(above:pitch,below:pitch,f)}else{f}
  }
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  {
    set heading(numbering:if m("number_headings",d:true){"1.1"}else{none})
    counter(heading).update(0)
    show heading.where(level:1):h=>{flip();h}
    s("body")
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    flip();h1([Bibliography],listed:true)
    flat(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap))
  }
  if s("appendix")!=[] {
    flip()
    in-appendix.update(true)
    v(166pt);h1([APPENDICES],listed:true);flip()
    counter(heading).update(0)
    set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1 {[Appendix #numbering("A",a.first()):]}else{numbering("A.1",..a)}})
    show heading.where(level:1):h=>{flip();align(center,h)}
    show heading.where(level:1):set heading(supplement:[Appendix])
    let ap=s("appendix")
    let nodes=if ap.func()==[].func(){ap.children}else{(ap,)}
    let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if first==none{heading([Appendix],numbering:none);nodes.join()}
    else if first>0{
      let intro=nodes.slice(0,first)

      ((nodes.at(first),)+intro+nodes.slice(first+1)).join()
    }else{ap}
  }
}
