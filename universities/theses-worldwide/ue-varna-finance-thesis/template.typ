#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let en=meta.lang_code=="en"
  let tr(bg,en-text)=if en{en-text}else{bg}
  let table-name=tr([Таблица],[Table])
  let figure-name=tr([Фиг.],[Figure])
  show: oni-academic-defaults.with(continued:(none,tr("продължение","Continued"),tr("продължение","Continued")))
  show: oni-figures.with(layout:q=>{
    if q.kind==table{
      q.captions
      q.words
      q.body
      if q.note!=none{
        block(width:100%,above:4pt,align(left,text(size:10pt,q.note)))
      }
    }else{
      q.body
      if q.note!=none{
        {
          show figure.caption:cap=>block(width:100%,sticky:false,align(center,[
            #set text(size:12pt,weight:"bold")
            #if cap.numbering!=none{cap.supplement;[ ];cap.counter.display(cap.numbering);[. ]}#cap.body#footnote(q.note)
          ]))
          q.captions
        }
      }else{
        q.captions
      }
    }
    q.footnotes
  })
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let master=p("degree",default:"master")=="master"
  let lead=8.7pt
  let c(body)=block(width:100%,align(center,body))
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:tr("bg","en"),size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:true),leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm),numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c(text(size:18pt,weight:"bold",tr([ИКОНОМИЧЕСКИ УНИВЕРСИТЕТ – ВАРНА],[UNIVERSITY OF ECONOMICS – VARNA])))
    c(text(size:16pt,weight:"bold",tr([КАТЕДРА „ФИНАНСИ“],[DEPARTMENT OF FINANCE])))
    line(length:100%,stroke:1pt)
    v(2fr)
    c(text(size:20pt,weight:"bold",upper(meta.title)))
    v(20pt)
    c(text(size:14pt,weight:"bold",tr(
      [(Дипломна работа за придобиване на образователно-квалификационната степен „#if master{[магистър]}else{[бакалавър]}“)],
      [(Thesis for the award of the #if master{[Master’s]}else{[Bachelor’s]} degree)]
    )))
    v(2fr)
    grid(columns:(1.15fr,1fr),column-gutter:14pt,align:(left+top,right+top),{
      set text(size:12pt)
      grid(columns:(auto,1fr),column-gutter:4pt,row-gutter:4pt,align:(left+top,left+top),
        tr([Дипломант:],[Candidate:]),if named{author}else{[]},
        tr([Специалност:],[Programme:]),p("program"),
        tr([Фак. №:],[Student ID:]),if named{p("student_id")}else{[]})
    },{
      set text(size:12pt)
      [#tr([Научен ръководител:],[Supervisor:])]
      if named and has(p("supervisor")){linebreak();p("supervisor")}
    })
    v(.65fr)
    c(tr([Варна],[Varna]))
    if has(p("year")){c(p("year"))}
  }
  next()
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading:set align(center)
  let section(title,body,listed:true,owned-heading:false)={
    next()
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,title)
      body
    }
  }
  if p("include_abstract",default:"no")!="yes" and has(s("abstract")){block(width:100%,above:6pt,below:6pt,tr([Резюмето не е включено в този PDF. Включете опцията за резюме.],[The abstract is not included in this PDF. Enable Include abstract to export it.]))}
  if p("include_abstract",default:"no")=="yes" and has(s("abstract")){
    section(tr([РЕЗЮМЕ],[ABSTRACT]),s("abstract"),listed:false)
    next()
  }
  let intro(t)=t in ([Увод],[УВОД],[Introduction],[INTRODUCTION],[Въведение],[ВЪВЕДЕНИЕ])
  let conclude(t)=t in ([Заключение],[ЗАКЛЮЧЕНИЕ],[Conclusion],[CONCLUSION],[Conclusions],[CONCLUSIONS])
  let chapter-label(n)={
    let words=tr(("ПЪРВА","ВТОРА","ТРЕТА","ЧЕТВЪРТА","ПЕТА","ШЕСТА","СЕДМА","ОСМА","ДЕВЕТА","ДЕСЕТА"),("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN"))
    [#tr([ГЛАВА],[CHAPTER]) #if n<=words.len(){words.at(n - 1)}else{str(n)}]
  }
  let hn(..ns)={
    let n=ns.pos()
    if n.len()==1{numbering("1",n.first())}
    else{numbering("1.1.",..n.slice(1))}
  }
  set heading(numbering:hn)
  let appnum(..ns)=if ns.pos().len()==1{[#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #str(ns.pos().first())]}else{numbering("1.1",..ns.pos())}
  show ref:it=>{
    let h=it.element
    if h!=none and h.func()==heading and h.level==1{
      if h.numbering==hn{
        if intro(h.body) or conclude(h.body){link(it.target,h.body)}
        else{link(it.target,[#tr([Глава],[Chapter]) #str(counter("varna-chapter").at(h.location()).first()+1)])}
      }else if h.numbering==appnum{
        link(it.target,[#tr([Приложение],[Appendix]) #counter(heading).at(h.location()).first()])
      }else if h.numbering==none{link(it.target,h.body)}else{it}
    }else{it}
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,tr([СЪДЪРЖАНИЕ],[CONTENTS]))
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>{
        let h=e.element
        if h.func()==heading and h.level==1{
          let title=if h.numbering==hn and not intro(h.body) and not conclude(h.body){
            [#chapter-label(counter("varna-chapter").at(h.location()).first()+1). #upper(h.body)]
          }else if h.numbering==appnum{[#e.prefix() #e.body()]}else{e.body()}
          link(h.location(),e.indented([],[#text(size:14pt,weight:"bold",title) #box(width:1fr,e.fill) #e.page()]))
        }else{
          link(h.location(),e.indented(e.prefix(),[#text(size:12pt,weight:"bold",e.body()) #box(width:1fr,e.fill) #e.page()]))
        }
      }
      outline(title:none,depth:5,indent:12pt)
    }
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom,footer:context align(center,text(size:12pt,counter(page).display("1"))))
  show figure.where(kind:table):set figure(supplement:table-name,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:figure-name,numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom,separator:". ")
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,below:if cap.position==top{4pt}else{0pt},{
    set text(size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if cap.supplement==table-name{
      if cap.numbering!=none{align(right,[#cap.supplement #cap.counter.display(cap.numbering)])}
      align(center,cap.body)
    }else{
      align(center,[#if cap.numbering!=none{cap.supplement;[ ];cap.counter.display(cap.numbering);[. ]}#cap.body])
    }
  })
  show figure:set block(above:lead,below:lead)
  set table(stroke:.5pt,align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show table.cell.where(y:0):set text(weight:"bold")
  show table.cell.where(y:0):set align(center+horizon)
  set math.equation(numbering:"(1)",supplement:tr([Формула],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,justify:true)
  set footnote(numbering:"1")
  counter(heading).update(0)
  if has(s("introduction")){section(tr([УВОД],[INTRODUCTION]),s("introduction"),owned-heading:true)}
  {
    show heading.where(level:1,numbering:hn):h=>context{
      next()
      if intro(h.body) or conclude(h.body){
        block(width:100%,sticky:true,above:0pt,below:lead,align(center,upper(h.body)))
      }else{
        counter("varna-chapter").step()
        block(width:100%,sticky:true,above:0pt,below:lead,align(center,[#context chapter-label(counter("varna-chapter").get().first()) #linebreak() #upper(h.body)]))
      }
    }
    show heading.where(level:2):set align(left)
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:3):set align(left)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set align(left)
    show heading.where(level:4):set text(size:12pt,weight:"bold")
    show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set align(left)
    show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"bold")
    s("body")
  }
  if has(s("conclusion")){section(tr([ЗАКЛЮЧЕНИЕ],[CONCLUSION]),s("conclusion"),owned-heading:true)}
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([ЛИТЕРАТУРА],[REFERENCES]),{
      set text(size:10pt)
      set align(left)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      if has(s("bib_manual")){s("bib_manual"); parbreak()}
    {
        let raw=slots.at("bib_entries",default:())
        let numeric=raw.any(e=>e.label!=none)
        let entries=if numeric{raw}else{raw.sorted(key:e=>{
          let group=if e.at("type",default:"") in ("legislation","regulation","statute","webpage","report"){2}else if e.at("lang",default:"en") in ("bg","ru","uk","sr","mk"){0}else{1}
          (group,e.at("order",default:e.index))
        })}
        if entries.len()>0{
          let numbered=if numeric{entries}else{entries.enumerate().map(((i,e))=>{
            e.label=[#(i+1).]
            e
          })}
          oni-bib-default(mode:"hanging",entries:numbered,leading:0pt,entry-spacing:0pt,hanging-indent:0pt)
        }
      }
    })
  }
  if has(s("appendix")){
    next()
    set page(footer:context{
      if query(heading.where(level:1,numbering:appnum)).any(h=>h.location().page()==here().page()){
        align(center,text(size:12pt,counter(page).display("1")))
      }
    })
    counter(heading).update(0)
    {
      set heading(numbering:appnum,supplement:tr([Приложение],[Appendix]))
      show heading.where(level:1,numbering:appnum):h=>{
        next()
        align(right,upper(h))
      }
      s("appendix")
    }
  }
}
