#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,default:"")={let x=meta.at(k,default:default);if x==none{default}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],[ ],none,"")
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let en=m("title_en")
  let h-doc=[湖北理工学院成人高等教育或自学考试本科毕业（设计）论文]
  let zh-lab=[摘#h(4em)要]
  let en-lab=[ABSTRACT]
  let margins=(left:25mm,right:20mm,top:25mm,bottom:20mm)
  let body-leading=11.4pt
  let br()=pagebreak(weak:true)
  let clear(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,clear(x))
  let cn(x,size:12pt,weight:"regular",font:zh-serif)=text(x,size:size,font:font+latin-serif,weight:weight)
  let h1(x)=cn(x,size:14pt,font:zh-sans,weight:"bold")
  let mark(l)=[#metadata(none)#l]
  let z=<hbpu-cnsum>
  let e=<hbpu-ensum>
  let fm=<hbpu-first>
  let bm=<hbpu-main>
  let indent=2em
  set document(title:title,author:names)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:indent,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(..margins,top:117pt,bottom:105pt))[
      #set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      #mid(cn([湖北理工学院],size:36pt,font:zh-sans))
      #v(65pt)
      #mid(cn([#underline(m("graduation_year",default:"2027")) 届本科生毕业（设计）论文],size:18pt,font:zh-sans))
      #v(72pt)
      #let rows=(
        ([题　目],title),
        ([专　业],m("major")),
        ([学生姓名],names.join("、")),
        ([学生类型],if m("student_category")=="self"{[自学考试学生]}else{[成人高等教育学生]}),
        ([指导教师],m("supervisor")),
        ([指导教师职称],m("supervisor_title"))
      )
      #pad(left:20.7pt,right:14pt)[
        #for (i,(lab,val)) in rows.enumerate(){
          grid(columns:(if i==5{92pt}else{78pt},1fr),align:(left+top,left+top),
            cn(lab,size:14pt,weight:"bold"),
            if has(val){cn(if i==3{underline(val)}else{val},size:14pt,weight:"bold")}else{[]}
          )
          if i < 5 {v(22pt)}
        }
      ]
      #v(1fr)
      #mid(cn([完成日期：#if has(m("completion_date")){m("completion_date")}else{[　年　月　日]}],size:15pt,weight:"bold"))
    ]
  }
  if not blind or has(en){
    page[
      #v(165pt)
      #mid(cn(title,size:22pt,font:zh-sans,weight:"bold"))
      #if has(en){v(21pt);mid(text(en,font:latin-serif,size:22pt))}
    ]
  }
  let phase(p)=context{
    let front=query(fm).first().location().page()
    let body=query(bm).first().location().page()
    if p >= body{str(p - body + 1)}else if p >= front{numbering("I",p - front + 1)}else{""}
  }
  set page(header-ascent:0pt,footer-descent:0pt,
    header:[#place(top,dy:45.6pt,block(width:100%,mid(cn(h-doc,size:10.5pt))))#place(top+left,dy:63.2pt,line(length:100%,stroke:0.5pt))],
    footer:place(bottom,dy:-36pt,context{block(width:100%,mid(text(phase(here().page()),font:latin-serif,size:10.5pt)))})
  )
  mark(fm)
  let abs(k,l,label,key,anchor,english:false)={
    if has(s(k)){
      mark(anchor)
      if not english{v(23.8pt)}else{v(5pt)}
      mid(h1(l))
      v(9pt)
      {
        set text(font:if english{latin-serif}else{latin-serif+zh-serif})
        s(k)
      }
      let kw=m(key)
      if has(kw){
        let sep="；"
        let words=kw.replace(regex("[,，;；]\s*"),sep)
        v(8pt)
        clear([#cn(label,font:zh-sans,weight:"bold") #text(words,font:if english{latin-serif}else{latin-serif+zh-serif})])
      }
      br()
    }
  }
  abs("abstract",zh-lab,[关键词：],"keywords",z)
  abs("abstract-en",en-lab,[Keywords：],"keywords_en",e,english:true)
  let folio(loc)={
    let p=loc.page()
    let f=query(fm).first().location().page()
    let b=query(bm).first().location().page()
    if p >= b{str(p - b + 1)}else{numbering("I",p - f + 1)}
  }
  let toc-entry(loc,content,inset:0pt)=clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)]))
  let toc-line(loc,content,inset:0pt)=block(width:100%,above:0pt,below:0pt,
    grid(columns:(1fr,0pt),align:(left+horizon,horizon),
      clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)])),box(width:0pt,height:33pt)))
  let china(..nums)={
    let ns=nums.pos()
    if ns.len()==1 {[第 #ns.first() 章]}else{ns.map(str).join(".")}
  }
  {
    v(23.8pt)
    mid(h1([目#h(4em)录]))
    v(54pt)
    context {
      for (anchor,label) in ((z,[摘　要]),(e,en-lab)){
        let item=query(anchor).at(0,default:none)
        if item!=none{toc-line(item.location(),label)}
      }
    }
    v(9.9pt)
    {
      show outline.entry:it=>context{
        set text(top-edge:12pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,justify:false,leading:33pt - 12pt,spacing:33pt - 12pt)
        let hd=it.element
        let loc=hd.location()
        let printed=query(<hbpu-heading-position>).find(m=>m.value.source==loc)
        let dest=if printed==none{loc}else{printed.location()}
        let prefix=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(loc))+h(5pt)}
        toc-entry(dest,[#prefix#hd.body],inset:if hd.level==1{0pt}else{12pt})
      }
      outline(title:none,depth:2)
    }
    br()
  }
  mark(bm)
  let hdnum(it)=if it.numbering==none{[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(7pt)}
  set heading(numbering:china)
  show heading:it=>{
    if it.level==1{
      if it.numbering!=none{
        context { if counter(heading).at(it.location()).first() > 1 {br()} }
        v(23.8pt)
      }
      block(width:100%,sticky:true,above:0pt,below:12pt,mid(h1([
        #context [#metadata((source:it.location(),idx:counter(heading).at(it.location()).first()))<hbpu-heading-position>]
        #hdnum(it)#it.body
      ])))
    }else{
      block(width:100%,sticky:true,above:8pt,below:6pt,clear(cn([#hdnum(it)#it.body],weight:"bold")))
    }
  }
  let position-before(a,b) = a.page < b.page or (a.page==b.page and a.y < b.y)
  let c-no(sel,n)={
    let pos=here().position()
    let chap=query(<hbpu-heading-position>).filter(h=>h.value.idx > 0 and position-before(h.location().position(),pos)).at(-1,default:none)
    let cn=if chap==none{1}else{chap.value.idx}
    let base=if chap==none{0}else{query(sel).filter(e=>position-before(e.location().position(),chap.location().position())).len()}
    [#cn.#(n - base)]
  }
  let eq=math.equation.where(block:true)
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:n=>c-no(tab,n),supplement:[表])
  show figure.where(kind:image):set figure(numbering:n=>c-no(pic,n),supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:center+horizon,stroke:(x,y)=>(top:if y==0{1.1pt},bottom:if y==0{.6pt}))
  show table:t=>block(breakable:true,stroke:(bottom:1.1pt),t)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#c-no(eq,n))],number-align:right+horizon)
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:12pt,leading:body-leading,entry-spacing:body-leading))}
  if not blind and has(s("acknowledgements")){part([致　谢],s("acknowledgements"))}
  if has(s("appendix")){part([附录],{set heading(numbering:none,outlined:false); s("appendix")})}
}
