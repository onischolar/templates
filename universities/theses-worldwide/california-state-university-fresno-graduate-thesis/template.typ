#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let layout=m("layout",d:"APA master’s chapters")
  let edd=layout=="Ed.D. dissertation"
  let apa-layout=edd or layout=="APA master’s chapters"
  let sectioned=layout=="Master’s sections"
  let degree=if edd{"Doctorate in Education"}else if has(m("degree")){m("degree")}else{"Master of Science"}
  let dept=m("department")
  let date=m("date")
  let chair=if named{m("chair")}else{""}
  let others=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let dean=if named{m("dean")}else{""}
  let lead=12pt
  let single=1.8pt
  let active=("abstract","acknowledgements","body","bibliography","appendix","endnotes").any(k=>has(s(k)))
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:6pt),align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
  })
  show: oni-figures
  set document(title:if has(title){title}else{if edd{"Dissertation"}else{"Thesis"}},author:if has(person){(person,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1.2in,bottom:1in),header:none,footer:none,numbering:none)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let hidden()=[#metadata(none)<fresno-hidden>]
  let folio(fmt)=context{
    let suppress=query(<fresno-hidden>).any(x=>x.location().page()==here().page())
    if not suppress{align(right,counter(page).display(fmt))}
  }
  let footer(fmt)=context align(center,counter(page).display(fmt))
  let pyramid(t)=context{
    let rows=()
    let row=""
    for w in t.split(regex("\\s+")){
      let allowed=if rows.len()==0{432pt}else{calc.max(150pt,measure(rows.last()).width - 4pt)}
      let trial=if row==""{w}else{row+" "+w}
      if row!="" and measure(trial).width>allowed{
        rows.push(row)
        row=w
      }else{row=trial}
    }
    if has(row){rows.push(row)}
    rows.join(linebreak())
  }
  let major(x,listed:true,after:lead)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:[Front matter])
    show heading:h=>block(width:100%,above:9.6pt,below:after,sticky:true,align(center,text(weight:"regular",h.body)))
    heading(x)
  }
  if not edd and has(s("abstract")){
    major([ABSTRACT],listed:false,after:14.4pt)
    align(center,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if has(title){pyramid(upper(title))}
    })
    v(lead)
    s("abstract")
    if has(person) or has(date){
      v(24pt)
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if has(person){person;linebreak()}
      if has(date){date}
    }
    pagebreak()
    pagebreak()
  }
  counter(page).update(1)
  set page(numbering:if active{"i"}else{none},header:if active and not edd{folio("i")}else{none},header-ascent:14.4pt)
  if active and not edd{hidden()}
  align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(36pt)
    if has(title){pyramid(upper(title))}
    if active{v(1fr)}else{v(36pt)}
    if has(person){[by];linebreak();person}
    if edd and named{
      for x in m("prior_degrees").split(regex(";\\s*")).filter(has){linebreak();x}
    }
    if active{v(1fr)}else{v(36pt)}
    if edd{
      ("A dissertation","submitted in partial fulfillment of the requirements for the degree of").join(linebreak())
      v(36pt)
      degree
      v(36pt)
      ("Doctoral Program in Educational Leadership at Fresno State","Kremen School of Education and Human Development").join(linebreak())
      v(24pt)
    }else{
      ("A thesis","submitted in partial","fulfillment of the requirements for the degree of",degree).join(linebreak())
      if has(dept){linebreak();[in the #dept]}
      linebreak()
    }
    [California State University, Fresno]
    if has(date){linebreak();date}
    v(24pt)
  })
  let body=seq(s("body"))
  if active{
    set page(numbering:"i",header:if edd{none}else{folio("i")},header-ascent:14.4pt,footer:if edd{footer("i")}else{none},footer-descent:18pt)
    fresh()
    if edd{
      if has(s("abstract")){
        align(right,{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          if has(person){person;linebreak()}
          if has(date){date;linebreak()}
          [Educational Leadership]
        })
        align(center,{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          if has(title){pyramid(upper(title))}
        })
        major([Abstract],listed:false)
        s("abstract")
        fresh()
      }
    }
    if named and m("copyright",d:false) and has(person){
      hidden()
      v(1fr)
      align(center,if edd{[Copyright by #linebreak() #person #linebreak() #date]}else{[© #date #person]})
      v(24pt)
      fresh()
    }
    let sign-row(x,role:[])={
      let a=x.split(regex("\\s*\\|\\s*"))
      let fullname=a.at(0,default:"")
      let unit=a.at(1,default:dept)
      block(width:100%,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        grid(columns:(2fr,1fr),column-gutter:8pt,align:(left+bottom,right+bottom),[#fullname #role],[#unit])
        line(length:100%,stroke:.5pt)
      })
    }
    if named and (has(person) or has(chair) or others.len()>0){
      if edd{
        align(center,{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          ("California State University, Fresno","Kremen School of Education and Human Development","Doctoral Program in Educational Leadership").join(linebreak())
          v(36pt)
          [This dissertation was presented #linebreak() by]
          v(36pt)
          if has(person){person}
          v(36pt)
          [It was defended on]
          linebreak()
          if has(m("defense_date")){m("defense_date");linebreak()}
          [and approved by:]
        })
        v(24pt)
      }else{
        hidden()
        major([APPROVED],listed:false,after:single)
        align(center,[For the Department of #dept:])
        v(12pt)
        block(inset:(left:.5in,right:.5in),{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          [We, the undersigned, certify that the thesis of the following student meets the required standards of scholarship, format, and style of the university and the student’s graduate degree program for the awarding of the master’s degree.]
        })
        v(if others.len()>2{24pt}else{48pt})
        align(center,{
          if has(person){person}
          line(length:70%,stroke:.5pt)
          linebreak()
          [Thesis Author]
        })
        v(if others.len()>2{18pt}else{42pt})
      }
      block(inset:(left:.5in,right:.5in),{
        if has(chair){sign-row(chair,role:[(Chair)]);v(if others.len()>2{12pt}else{24pt})}
        for x in others{sign-row(x);v(if others.len()>2{12pt}else{24pt})}
      })
      if not edd and has(dean){
        v(1fr)
        align(center,{
          [For the University Graduate Committee:]
          v(24pt)
          dean
          line(length:70%,stroke:.5pt)
          linebreak()
          [Dean, Division of Graduate Studies]
        })
      }
      fresh()
    }
    if named and not edd and has(person){
      hidden()
      major([AUTHORIZATION FOR REPRODUCTION #linebreak() OF MASTER’S THESIS],listed:false)
      let choice=m("authorization",d:"Not selected")
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        grid(columns:(.6in,1fr),column-gutter:12pt,row-gutter:24pt,align:left+top,
          if choice=="Grant permission"{[✓]}else{line(length:.55in,stroke:.5pt)},
          [I grant permission for the reproduction of this thesis in part or in its entirety without further authorization from me, on the condition that the person or agency requesting reproduction absorbs the cost and provides proper acknowledgment of authorship.],
          if choice=="Permission required"{[✓]}else{line(length:.55in,stroke:.5pt)},
          [Permission to reproduce this thesis in part or in its entirety must be obtained from me.])
        v(80pt)
        [Signature of thesis author: #person]
        line(length:100%,stroke:.5pt)
      }
      fresh()
    }
    if named and has(s("acknowledgements")){
      if not edd{hidden()}
      major([ACKNOWLEDGMENTS],listed:false)
      s("acknowledgements")
      fresh()
    }
    let listing(target,lists:false)={
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(above:12pt,below:0pt,link(e.element.location(),e.indented(
        if lists{[#e.prefix()#if not apa-layout{[.]}]}else if e.element.supplement==[Chapter]{[CHAPTER #e.prefix():]}else if e.element.supplement==[Appendix] and e.element.numbering!=none{[APPENDIX #e.prefix():]}else{e.prefix()},
        [#if not lists and e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.12em)) #e.page()]
      )))
      align(right,[Page])
      outline(title:none,target:target,indent:18pt)
    }
    if body.any(x=>lev(x)>0) or ("bibliography","appendix").any(k=>has(s(k))){
      if not edd{hidden()}
      major([TABLE OF CONTENTS],listed:false,after:single)
      listing(heading.where(outlined:true))
      fresh()
    }
    context{
      if query(figure.where(kind:table,outlined:true)).len()>0{
        if not edd{hidden()}
        major([LIST OF TABLES],after:lead)
        listing(figure.where(kind:table,outlined:true),lists:true)
        fresh()
      }
      if query(figure.where(kind:image,outlined:true)).len()>0{
        if not edd{hidden()}
        major([LIST OF FIGURES],after:lead)
        listing(figure.where(kind:image,outlined:true),lists:true)
        fresh()
      }
    }
    if body.len()>0 or ("bibliography","appendix","endnotes").any(k=>has(s(k))){
      set page(numbering:"1",header:folio("1"),header-ascent:14.4pt,footer:none)
      counter(page).update(1)
      fresh()
      hidden()
      set heading(numbering:none,supplement:[Section],outlined:false)
      let run=if apa-layout{(5,6)}else{(4,)}
      let sel=if apa-layout{selector(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4))}else{selector(heading.where(level:2)).or(heading.where(level:3))}
      show sel:set par(first-line-indent:0pt,leading:single,spacing:single)
      show sel:set block(above:24pt,below:12pt,sticky:true)
      show heading.where(level:1):h=>block(width:100%,above:9.6pt,below:21.6pt,sticky:true,align(center,text(weight:"regular",[
        #if not sectioned{[CHAPTER #numbering("1",counter(heading).at(h.location()).first()): ]}
        #upper(h.body)
      ])))
      show heading.where(level:2):h=>align(center,if apa-layout{strong(h.body)}else{underline(h.body)})
      show heading.where(level:3):h=>align(left,if apa-layout{strong(h.body)}else{underline(h.body)})
      show heading.where(level:4):h=>if apa-layout{align(left,strong(emph(h.body)))}else{underline[#h.body. ]}
      show heading.where(level:5):h=>if apa-layout{strong[#h.body. ]}else{h.body}
      show heading.where(level:6):h=>if apa-layout{strong(emph[#h.body. ])}else{h.body}
      set figure(numbering:"1",gap:8pt)
      show figure:set block(above:24pt,below:24pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:if apa-layout{top}else{bottom})
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        if apa-layout{
          strong[#c.supplement #c.counter.display(c.numbering)]
          linebreak()
          emph(c.body)
        }else{[#c.supplement #c.counter.display(c.numbering). #c.body]}
      }))
      set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.5pt)
      show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
      show quote.where(block:true):set block(inset:(left:.5in,right:0pt))
      counter(heading).update(0)
      let styled={
        for item in body{
          let d=lev(item)
          if d==1{
            fresh()
            hidden()
            counter(footnote).update(0)
            set heading(numbering:if sectioned{none}else{"1"},supplement:if sectioned{[Section]}else{[Chapter]},outlined:true)
            item
          }else if d==2 or (edd and d in (3,4)){
            set heading(numbering:none,supplement:[Section],outlined:true)
            item
          }else{item}
        }
      }
      if apa-layout{
        oni-run-in-headings(styled,levels:run)
      }else{
        show heading.where(level:4):h=>underline[#h.body. ]
        oni-run-in-headings(styled,levels:run)
      }
      if has(s("bibliography")){
        fresh()
        if not edd{hidden()}
        if not edd{
          v(1fr)
          major([REFERENCES],after:0pt)
          v(1fr)
          fresh()
          hidden()
          major([REFERENCES],listed:false,after:lead)
        }else{major([REFERENCES],after:lead)}
        render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:lead,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        counter(heading).update(0)
        let app=seq(s("appendix"))
        if not edd{
          hidden()
          v(1fr)
          major([APPENDICES],after:0pt)
          v(1fr)
          fresh()
        }
        let divider(h)=block(width:100%,above:9.6pt,below:lead,sticky:true,align(center,text(weight:"regular",[
          APPENDIX #numbering("A",counter(heading).at(h.location()).first()): #upper(h.body)
        ])))
        if not app.any(i=>lev(i)==1){
          set heading(numbering:"A",supplement:[Appendix],outlined:true)
          show heading.where(level:1):divider
          if not edd{hidden();v(1fr)}
          heading([Supplementary material])
          if not edd{v(1fr);fresh()}
        }
        for item in app{
          if lev(item)==1{
            fresh()
            if not edd{hidden();v(1fr)}
            set heading(numbering:"A",supplement:[Appendix],outlined:true)
            show heading.where(level:1):divider
            item
            if not edd{v(1fr);fresh()}
          }else if lev(item)>1{
            set heading(numbering:none,supplement:[Appendix section],outlined:false)
            item
          }else{item}
        }
      }
      if has(s("endnotes")){fresh();hidden();major([NOTES]);s("endnotes")}
    }
  }
}
