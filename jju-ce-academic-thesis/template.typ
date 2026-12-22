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
  let zh-lab=[摘　要]
  let en-lab=[Abstract]
  let margins=(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm)
  let body-leading=11.4pt
  let br()=pagebreak(weak:true)
  let clear(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,clear(x))
  let cn(x,size:12pt,weight:"regular",font:zh-serif)=text(x,size:size,font:font+latin-serif,weight:weight)
  let h1(x)=cn(x,size:16pt,font:zh-sans,weight:"bold")
  let mark(l)=[#metadata(none)#l]
  let z=<jju-cnsum>
  let e=<jju-ensum>
  let fm=<jju-first>
  let bm=<jju-main>
  let indent=2em
  set document(title:title,author:names)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:indent,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(..margins,top:132pt,bottom:75pt))[
      #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      #mid(image("jju-wordmark.png",width:98.93mm))
      #v(9pt)
      #mid(text([JIU JIANG UNIVERSITY],size:21pt,font:latin-serif))
      #v(42pt)
      #mid(cn([毕#h(.4em)业#h(.4em)论#h(.4em)文],size:32pt,font:zh-sans,weight:"bold"))
      #v(61pt)
      #let rows=(
        ([题　　目],title),
        ([英文题目],en),
        ([学　　号],m("student_id")),
        ([专　　业],m("major")),
        ([姓　　名],names.join("、")),
        ([年　　级],m("cohort")),
        ([指导教师],m("supervisor"))
      )
      #pad(left:17pt,right:25pt)[
        #for (lab,val) in rows{
          grid(columns:(74pt,1fr),align:(left+top,center+top),
            cn(lab,size:16pt,font:zh-kai),
            if has(val){cn(underline(val),size:if lab==[英文题目]{14pt}else{16pt},font:if lab==[英文题目]{latin-serif}else{zh-kai})}else{line(length:100%,stroke:.5pt)}
          )
          v(21pt,weak:true)
        }
      ]
      #v(1fr)
      #mid(cn([九江学院继续教育学院],size:18pt))
      #v(14pt)
      #mid(cn(if has(m("completion_date")){m("completion_date")}else{[　　年　月]},size:16pt))
    ]
  }
  if blind and (has(title) or has(en)){
    page(margin:(..margins,top:205pt))[
      #mid(h1(title))
      #if has(en){v(19pt);mid(text(en,size:16pt,font:latin-serif))}
    ]
  }
  let fm2=<jju-declaration>
  let phase(p)=context{
    let front=query(fm).first().location().page()
    let body=query(bm).first().location().page()
    let decl=query(fm2).at(0,default:none)
    if decl!=none and p>=decl.location().page(){str(p - decl.location().page() + 1)}
    else if p >= body{str(p - body + 1)}
    else if p >= front{numbering("I",p - front + 1)}else{""}
  }
  set page(header:none,footer-descent:0pt,
    footer:place(bottom,dy:-55.4pt,context{block(width:100%,mid(text(phase(here().page()),font:latin-serif,size:10.5pt)))})
  )
  mark(fm)
  let abs(k,l,label,key,anchor,english:false)={
    if has(s(k)){
      mark(anchor)
      v(15pt)
      mid(if english{text(l,size:16pt,font:latin-serif,weight:"bold")}else{cn(l,size:16pt,weight:"bold")})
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
  abs("abstract",zh-lab,[【关键词】：],"keywords",z)
  abs("abstract-en",en-lab,[Key words:],"keywords_en",e,english:true)
  let folio(loc)={
    let p=loc.page()
    let f=query(fm).first().location().page()
    let b=query(bm).first().location().page()
    if p >= b{[(#(p - b + 1))]}else{numbering("I",p - f + 1)}
  }
  let toc-line(loc,content,inset:0pt)=block(width:100%,above:0pt,below:0pt,
    grid(columns:(1fr,0pt),align:(left+horizon,horizon),
      clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)])),box(width:0pt,height:23.4pt)))
  let skip-hd(x)=x.has("body") and x.body.has("text") and x.body.text.replace("　","").replace(" ","") in ("引言","前言","绪论","结论","结束语")
  let chapter-at(loc)=query(heading.where(level:1)).filter(h=>h.numbering!=none and not skip-hd(h) and (h.location().page( ) < loc.page() or (h.location().page()==loc.page() and h.location().position().y<=loc.position().y))).len()
  let china(..nums)={
    let ns=nums.pos()
    if ns.len()==1 {[第#numbering("一",ns.first())章]}else if ns.len()==2{[#numbering("一",ns.last())、]}else if ns.len()==3{[（#numbering("一",ns.last())）]}else{ns.map(str).join(".")}
  }
  if m("toc",default:true)!=false{
    v(15pt)
    mid(h1([目　录]))
    v(20pt)
    context {
      for (anchor,label) in ((z,[摘　要]),(e,en-lab)){
        let item=query(anchor).at(0,default:none)
        if item!=none{toc-line(item.location(),label)}
      }
    }
    {
      show outline.entry:it=>context{
        let hd=it.element
        let loc=hd.location()
        let printed=query(<jju-heading-position>).find(m=>m.value.source==loc)
        let dest=if printed==none{loc}else{printed.location()}
        let prefix=if hd.numbering==none or (hd.level==1 and skip-hd(hd)){[]}else if hd.level==1{[第#numbering("一",calc.max(1,chapter-at(loc)))章]+h(5pt)}else{numbering(hd.numbering,..counter(heading).at(loc))+h(5pt)}
        toc-line(dest,[#prefix#hd.body],inset:if hd.level==1{0pt}else{12pt})
      }
      outline(title:none,depth:2)
    }
    br()
  }
  mark(bm)
  let hdnum(it)=if it.numbering==none or (it.level==1 and skip-hd(it)){[]}else{context if it.level==1{[第#numbering("一",calc.max(1,chapter-at(it.location())))章]+h(7pt)}else{numbering(it.numbering,..counter(heading).at(it.location()))+h(7pt)}}
  set heading(numbering:china)

  show heading:it=>{
    if it.level==1{
      if it.numbering!=none{
        context { if counter(heading).at(it.location()).first() > 1 {br()} }
        v(16pt)
      }
      block(width:100%,sticky:true,above:0pt,below:12pt,mid(h1([
        #context [#metadata((source:it.location(),idx:if it.numbering==none or skip-hd(it){0}else{chapter-at(it.location())}))<jju-heading-position>]
        #hdnum(it)#it.body
      ])))
    }else{
      block(width:100%,sticky:true,above:body-leading,below:0pt,clear(cn([#hdnum(it)#it.body],size:if it.level==2{14pt}else{12pt},font:zh-sans)))
    }
  }
  let position-before(a,b) = a.page < b.page or (a.page==b.page and a.y < b.y)
  let c-no(sel,n)={
    let pos=here().position()
    let chap=query(<jju-heading-position>).filter(h=>h.value.idx > 0 and position-before(h.location().position(),pos)).at(-1,default:none)
    let cn=if chap==none{1}else{chap.value.idx}
    let base=if chap==none{0}else{query(sel).filter(e=>position-before(e.location().position(),chap.location().position())).len()}
    [#(cn)-#(n - base)]
  }
  let eq=math.equation.where(block:true)
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:n=>c-no(tab,n),supplement:[表])
  show figure.where(kind:image):set figure(numbering:n=>c-no(pic,n),supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:zh-kai+latin-serif)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:center+horizon,stroke:.6pt)
  let native-grid=(x,y)=>.6pt
  show table:it=>if it.stroke==native-grid {it}else{context{
    let first=here().position()
    let header=it.children.find(x=>x.func()==table.header)
    if header==none{it}else{
      let cont=context{
        if here().page()>first.page{
          let q=query(tab).filter(x=>not position-before(first,x.location().position())).at(-1,default:none)
          if q!=none{
            let pos=q.location().position()
            let chap=query(<jju-heading-position>).filter(h=>h.value.idx>0 and position-before(h.location().position(),pos)).at(-1,default:none)
            let n=counter(tab).at(q.location()).first()
            let base=if chap==none{0}else{query(tab).filter(e=>position-before(e.location().position(),chap.location().position())).len()}
            align(right,cn([续表#(if chap==none{1}else{chap.value.idx})-#(n - base)],size:10.5pt,font:zh-kai))
          }
        }
      }
      let head=table.header(table.cell(colspan:it.columns.len(),inset:0pt,stroke:none,cont),..header.children,repeat:true)
      table(columns:it.columns,align:it.align,inset:it.inset,stroke:native-grid,..it.children.map(x=>if x==header{head}else{x}))
    }
  }}
  show table.cell:it=>{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    if it.body.has("text") and it.body.text.len()>32{align(left+horizon,it)}else{it}
  }
  set math.equation(numbering:n=>[(#c-no(eq,n))],number-align:right+horizon)
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("appendix")){part([附录],{set heading(numbering:none,outlined:false);s("appendix")})}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:12pt,leading:body-leading,entry-spacing:body-leading))}
  if not blind and has(s("acknowledgements")){part([致　谢],s("acknowledgements"))}
  if not blind{
    br()
    mark(fm2)
    v(15pt)
    mid(cn([郑重声明],size:16pt,weight:"bold"))
    v(38pt)
    block(width:100%)[#set par(leading:36.9pt,spacing:11.4pt,justify:false);本人的毕业论文(设计)是在指导老师的指导下独立撰写并完成的，毕业论文没有剽窃、抄袭、造假等违反学术道德、学术规范的行为，本人保证没有知识产权争议，并愿意承担由此而产生的法律责任，特此郑重声明。]
    v(44pt)
    align(right,clear([毕业论文(设计)作者（签名：不准打印）：#h(34pt)]))
    v(25pt)
    align(right,clear([　年　月　日#h(34pt)]))
  }
}
