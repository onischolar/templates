#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"")
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let sub=m("subtitle")
  let mp=(top:35mm,bottom:25mm,left:35mm,right:20mm)
  let f=latin-serif+zh-serif
  let lead=6pt
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let tx(x,size:12pt,font:f,bold:false)=text(x,size:size,font:font,weight:if bold{"bold"}else{"regular"})
  let black(x,size:12pt,bold:true)=tx(x,size:size,font:zh-sans,bold:bold)
  let cover-field(x)=tx(x,size:16pt,font:zh-fangsong)
  let center-line(x)=align(center,plain(x))
  let br()=pagebreak(weak:true)
  set document(title:title,author:names)
  set text(font:f,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:mp,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  let rule(w,x,al:center)=block(width:w,stroke:(bottom:.7pt),inset:(bottom:1pt),above:0pt,below:0pt,align(al,plain(x)))
  if not blind{
    page(margin:(top:109pt,bottom:70pt,left:70pt,right:70pt))[
      #set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      #center-line(tx([北京农业职业学院],size:22pt,bold:true))
      #v(3pt)
      #context center-line(tx([#box(rule(calc.min(150pt,calc.max(50pt,measure(tx(m("graduation_cohort"),size:22pt,bold:true)).width + 2pt)),[#m("graduation_cohort")]))届毕业论文],size:22pt,bold:true))
      #v(40pt)
      #pad(left:56pt,right:28pt)[
        #grid(columns:(78pt,1fr),align:top,
          black([论文题目：],size:16pt),
          black([#title#if has(sub){linebreak();[——#sub]}],size:16pt))
      ]
      #context {
        let fields=(([教学单位：],m("department")),([专　　业：],m("major")),([班　　级：],m("class_group")),([学生姓名(学号)：],[#names.join("、")#if has(m("student_id")){[ (#m("student_id"))]}]),([指导教师：],m("supervisor")),([完成日期：],if has(m("completion_date")){m("completion_date")}else{[　年　月　日]}))
        let nominal(i)=if i==3{130pt}else if i>3{105pt}else{114pt}
        let wide=fields.enumerate().any(pair=>measure(cover-field(pair.last().last())).width > nominal(pair.first())+2pt)
        v(if wide{45pt}else{67pt})
        pad(left:if wide{72pt}else{138pt},right:10pt,{
          for (i,(lbl,val)) in fields.enumerate(){
            let n=if i==3{129pt}else{80pt}
            let target=if wide{calc.min(225pt,calc.max(nominal(i),measure(cover-field(val)).width + .5pt))} else if i in (3,5){calc.min(174pt,calc.max(nominal(i),measure(cover-field(val)).width + .5pt))}else{nominal(i)}
            grid(columns:(n,target),align:(left+top,center+top),cover-field(lbl),rule(100%,cover-field(val)))
            if i < 5 {v(5pt)}
          }
        })
      }
    ]
  }
  if has(s("abstract")){
    center-line(black([摘要],size:16pt))
    v(19pt)
    {set text(size:14pt);set par(leading:7pt,spacing:7pt);s("abstract")}
    if has(m("keywords")){
      v(19pt)
      plain([#black([关键词],size:14pt,bold:false)#tx([：#m("keywords").replace(regex("[,，;；]\\s*"),"；")],size:14pt)])
    }
    br()
  }
  let circ(n)=if n <= 20{str.from-unicode(0x245f+n)}else{str(n)}
  let num(..xs)={
    let a=xs.pos()
    let n=a.last()
    if a.len()==1{numbering("一、",n)}
    else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1．",n)}
    else if a.len()==4{numbering("（1）",n)}
    else{circ(n)}
  }
  let bodymark=<bvca-body-start>
  let headingmark=<bvca-heading-position>
  let appmark=<bvca-appendix-heading>
  let folio(p)=str(p - query(bodymark).first().location().page()+1)
  let headnum(h)=if h.numbering==none{[]}else{context [#numbering(h.numbering,..counter(heading).at(h.location()))]}
  let heading-label(it)={
    let n=headnum(it)
    if it.level==3{[#n#h(1em)#it.body]}else{[#n#it.body]}
  }
  {
    center-line(tx([目录],size:15pt))
    v(21pt)
    {
      show outline.entry:e=>context{
        let it=e.element
        let hit=query(headingmark).find(a=>a.value==it.location())
        let app=query(appmark).find(a=>a.value.src==it.location())
        let point=if app!=none{app.location()}else if hit!=none{hit.location()}else{it.location()}
        let t=if app==none{heading-label(it)}else if app.value.synthetic{[附录 #app.value.n]}else{[附录 #app.value.n　#it.body]}
        let row=if it.level==1{black(t,bold:false)}else{tx(t)}
        block(width:100%,above:0pt,below:6pt,plain(link(point,[
          #h((it.level - 1)*12pt)#row#h(4pt)#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#folio(point.page())
        ])))
      }
      outline(title:none,depth:5)
    }
    br()
  }
  let running=block(width:100%,above:0pt,below:0pt,grid(columns:(auto,1fr),column-gutter:8pt,
    align:left+top,plain(tx([北京农业职业学院毕业论文],size:10.5pt)),align(right,plain(tx(title,size:10.5pt,font:zh-kai)))))
  set page(header-ascent:16%,footer-descent:31%,header:running,
    footer:context center-line(tx(folio(here().page()),size:10.5pt)))
  [#metadata(none)<bvca-body-start>]
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level
    let t=[#metadata(it.location())<bvca-heading-position>#heading-label(it)]
    block(width:100%,sticky:true,above:if l==1{8pt}else{lead},below:lead,
      if l <= 2{plain(black(t,size:if l==1{14pt}else{12pt}))}else{pad(left:if l >= 4{24pt}else{0pt},plain(tx(t)))})
  }
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  let eq=math.equation.where(block:true)
  show figure:set align(center)
  show tab:set figure(supplement:[表],numbering:"1")
  show pic:set figure(supplement:[图],numbering:"1")
  show tab:set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  set table(stroke:.45pt,align:center+horizon)
  let outer=(x,y)=>.45pt
  show table:t=>if t.stroke==outer{t}else{
    let old=t.children.find(x=>x.func()==table.header)
    if old==none{t}else{context{
      let start=here().page()
      let note=context{if here().page()>start{
        block(above:0pt,below:0pt,inset:(bottom:3pt),width:100%,align(left,plain(tx([（续表）],size:10.5pt))))
      }}
      let hd=table.header(table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,note),..old.children,repeat:true)
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:outer,..t.children.map(x=>if x==old{hd}else{x}))
    }}
  }
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  set footnote.entry(gap:lead,indent:8pt)
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("appendix")){
    br()
    counter(tab).update(0)
    counter(pic).update(0)
    counter(eq).update(0)
    let ap=counter("bvca-appendix")
    let has-h1(x)=if x.func()==heading{x.fields().at("level",default:x.fields().at("depth",default:1))==1}
      else if x.has("children"){x.children.any(has-h1)}
      else if x.has("body"){has-h1(x.body)}else{false}
    let synthetic=not has-h1(s("appendix"))
    {
      set heading(numbering:none)
      show heading.where(level:1):it=>{
        ap.step()
        block(sticky:true,above:0pt,below:8pt,plain(black(context[
          #metadata((src:it.location(),n:ap.get().first(),synthetic:oni-is-bare-app(it.body)))<bvca-appendix-heading>附录 #ap.display("1")#if not oni-is-bare-app(it.body) and it.body!=[]{[　#it.body]}
        ],size:14pt)))
      }
      if synthetic{heading(outlined:true,oni-bare-app-cn)}
      s("appendix")
    }
  }
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt))}
  if not blind and has(s("acknowledgements")){part([致谢],s("acknowledgements"))}
}
