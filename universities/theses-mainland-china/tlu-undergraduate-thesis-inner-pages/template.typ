#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind {()}else {meta.authors.map(a=>a.name)}
  let val(k,d:"")={let x=meta.at(k,default:none);if x==none {d}else {x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let sci=val("discipline")=="理工科"
  let t=meta.title
  let margin=(left:25mm,right:20mm,top:25mm,bottom:25mm)
  let para=6pt
  set document(title:t,author:names)
  set page(paper:"a4",margin:margin,header:none,footer:none)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:para,spacing:para,first-line-indent:(amount:24pt,all:true),justify:true)
  set footnote(numbering:"1")
  show footnote.entry: set text(size:9pt)
  let br()=pagebreak(weak:true)
  let center-head(x)=align(center,text(size:15pt,weight:"bold",top-edge:15pt,x))
  let numbered(..xs)={
    let n=xs.pos()
    let z=n.last()
    if sci {
      if n.len()==1 {numbering("第1章",z)}else {n.map(str).join(".")}
    }else {
      if n.len()==1 {numbering("一、",z)}
      else if n.len()==2 {numbering("（一）",z)}
      else if n.len()==3 {numbering("1.",z)}
      else if n.len()==4 {numbering("（1）",z)}
      else if z<=20 {str.from-unicode(0x2460 + z - 1)}else {numbering("（1）",z)}
    }
  }
  set heading(numbering:numbered)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:15pt,weight:"bold",top-edge:15pt)
  show heading.where(level:2):set text(font:zh-strong,size:12pt)
  show heading: it=>{
    if not sci and it.depth>=2 {block(inset:(left:24pt),above:0pt,below:0pt,it)}
    else {it}
  }
  show figure.where(kind:image): it=>block(above:7pt,below:7pt,it)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
  show figure.where(kind:table):set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show table.cell:set align(center)
  set super(size:9pt)
  let bodymark=<tlu-main>
  let page-at(at)=context {
    let start=query(bodymark).first().location().page()
    at.page() - start + 1
  }
  let dot=text(font:latin-serif,size:10.5pt,[.])
  let outline-row(a,at,bold:false)=block(width:100%,above:0pt,below:6pt,{
    set text(size:12pt,overhang:false,weight:if bold {"bold"}else {"regular"})
    set par(first-line-indent:0pt,justify:false)
    link(at,[#a#box(width:1fr,repeat(dot,gap:0.45pt))#page-at(at)])
  })
  let body=s("body")
  context if query(heading.where(outlined:true)).len()>0 {
    center-head([目录])
    v(18pt)
    {
      show outline.entry:e=>context {
        let item=e.element
        let at=item.location()
        let lead=if item.numbering==none {[]}else {[#numbering(item.numbering,..counter(heading).at(at))#h(6pt)]}
        outline-row([#lead#item.body],at,bold:item.depth==1)
      }
      outline(title:none,depth:2)
    }
  }
  let list-fig(kind,title)=context {
    let figs=query(figure.where(kind:kind,outlined:true)).filter(i=>i.caption!=none)
    if figs.len()>0 {
      br()
      align(left,text(weight:"bold",title))
      v(18pt)
      for f in figs {
        let at=f.location()
        let n=numbering(f.numbering,counter(figure.where(kind:kind)).at(at).first())
        outline-row([#f.supplement #n #f.caption.body],at)
      }
    }
  }
  list-fig(image,[插图清单])
  list-fig(table,[表格清单])
  let summary(k,tk,kw,label,keyword,en:false)=if has(s(k)) {
    br()
    let heading=if en {val(tk)}else {t}
    if has(heading) {center-head(heading);v(7pt)}
    center-head(label)
    v(18pt)
    s(k)
    let words=val(kw,d:())
    if words!=() and words!="" {
      set par(first-line-indent:0pt,justify:false)
      [#strong(keyword)#words.replace(regex("[,，;；] *"),if en {"; "}else {"；"})]
    }
  }
  summary("abstract","title","keywords",[摘　　　　要],[关键词：])
  summary("abstract-en","title_en","keywords_en",[Abstract],[Key words: ],en:true)
  br()
  set page(margin:margin,header-ascent:27.3%,footer-descent:13%,header:context {
    let start=query(bodymark).first().location().page()
    let p=here().page() - start + 1
    if p>0 {
      set text(size:9pt,top-edge:9pt)
      align(center,if calc.odd(p) {[铜陵学院毕业论文（设计）]}else if names.len()>0 {[#names.join("、")：#t]}else {t})
    }
  },footer:context {
    let start=query(bodymark).first().location().page()
    let p=here().page() - start + 1
    if p>0 {align(center,text(font:latin-serif,size:9pt,"-"+str(p)+"-"))}
  })
  [#metadata(none)#bodymark]
  let intro=val("intro")
  if has(intro) {heading(level:1,numbering:none,[引言]);intro}
  let roman(n)=if n<=12 {str.from-unicode(0x2160 + n - 1)}else {numbering("I",n)}
  let with-numbers(content,appendix:false)={
    if appendix {counter(heading).update(0)}
    let fresh()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let run(items)=if items.len()>0 {context {
      let chapter=counter(heading).get().first()
      let prefix=if appendix {numbering("A",calc.max(chapter,1))}else {str(calc.max(chapter,1))}
      let make(n)=prefix+"-"+str(n)
      show figure.where(kind:image):set figure(numbering:make,supplement:[图],gap:6pt)
      show figure.where(kind:table):set figure(numbering:make,supplement:[表],gap:6pt)
      set math.equation(numbering:n=>[(#make(n))],supplement:[式])
      if appendix{set heading(numbering:"A.1");items.join()}else{items.join()}
    }}
    let pending=()
    for it in (if content.func()==[].func() {content.children}else {(content,)}) {
      if it.func()==heading and it.at("depth",default:1)==1 and it.at("outlined",default:true) {
        run(pending);pending=()
        fresh()
        if appendix {{set heading(numbering:(..y)=>if y.pos().len()==1{"附录 "+numbering("A",y.pos().first())+" "}else{numbering("A.1",..y.pos())});it}}else {it}
      }else {pending.push(it)}
    }
    run(pending)
  }
  if has(body) {with-numbers(body)}
  if has(s("bibliography")) {
    heading(level:1,numbering:none,[参考文献])
    set text(size:12pt)
    render-bib(s("bibliography"))
  }
  if not blind and has(s("acknowledgements")) {
    heading(level:1,numbering:none,[致谢])
    s("acknowledgements")
    align(right,[签名：　　　　　　　　　])
  }
  if has(s("appendix")) {with-numbers(s("appendix"),appendix:true)}
}
