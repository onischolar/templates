#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)}else {()}
  let p(k,priv:false)={
    let x=meta.at(k,default:none)
    if x==none or (priv and not named) {""}else {str(x)}
  }
  let get(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let br()=pagebreak(weak:true)
  let dims=(top:30mm,bottom:30mm,left:25mm,right:25mm)
  let song=latin-serif+zh-serif
  let he=zh-strong
  let bodygap=11.4pt
  let ct(t,sz:16pt,font:he)=align(center,text(font:font,size:sz,top-edge:sz,weight:"regular",t))
  set document(title:meta.title,author:authors)
  set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:24pt,all:true),leading:bodygap,spacing:bodygap,justify:true)
  set page(paper:"a4",margin:dims,header:none,footer:none)
  if named {
    set page(margin:(..dims,top:113.4pt,bottom:55pt))
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,image("ztbu-wordmark.png",width:250.8pt))
    v(0pt)
    align(center,move(dy:-2.96pt,text(font:he,size:36pt,top-edge:36pt,if p("document_type")=="design" {[本科毕业设计]}else {[本科毕业论文]})))
    v(59.12pt)
    let item-title=block(width:100%,{
      set par(leading:12.5pt,spacing:12.5pt)
      ct(meta.title,sz:26pt)
    })
    item-title
    let data=(([院部名称],p("college",priv:true)),([姓　　名],authors.join("、")),([学　　号],p("student_id",priv:true)),
      ([专　　业],p("major",priv:true)),([届　　别],p("cohort",priv:true)),([指导教师],p("supervisor",priv:true)))
    let field(x)=block(width:231.25pt,stroke:(bottom:0.48pt),below:0pt,above:0pt,inset:(bottom:5.3pt),align(center,x))
    let cells=data.map(x=>(x.first(),field(x.last()))).flatten()
    let fields=text(font:he,size:14pt,top-edge:14pt,grid(columns:(62.35pt,231.25pt),row-gutter:9.55pt,align:(left,center),..cells))
    context {
      let th=measure(block(width:160mm,item-title)).height
      let fh=measure(block(width:294pt,fields)).height
      v(calc.max(8pt,148.83pt - calc.max(0pt,th - 26pt) - calc.max(0pt,fh - 165pt)))
    }
    align(center,pad(left:5.5pt,fields))
    let date=p("completion_date",priv:true)
    if date!="" {v(50pt);ct(date,sz:14pt,font:zh-kai)}
  }
  let ff=<ztbu-front>
  let bf=<ztbu-body>
  let folio(k,fmt)=context{
    let i=here().page() - query(k).first().location().page() + 1
    if i>0 {align(center,text(font:song,size:9pt,top-edge:9pt,numbering(fmt,i)))}
  }
  let chinese=p("heading_style")=="chinese"
  let nums(..args)={
    let n=args.pos()
    if n.len()>3 {numbering("（1）",n.last())}
    else if not chinese {n.map(str).join(".")}
    else if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else {numbering("1.",n.last())}
  }
  set heading(numbering:nums)
  let contents(it)=context{
    let e=it.element
    let at=e.location()
    let n=if e.numbering==none {[]}else {[#numbering(e.numbering,..counter(heading).at(at))#h(12pt)]}
    let pg=at.page() - query(bf).first().location().page() + 1
    block(width:100%,above:0pt,below:bodygap,link(at,[
      #h((e.depth - 1)*12pt)#n#e.body#box(width:1fr,repeat([.],gap:1pt))#pg
    ]))
  }
  let ab=get("abstract")
  let en=get("abstract-en")
  if has(ab) or has(en) {
    set page(margin:dims,footer-descent:27.65%,footer:folio(ff,"I"))
    [#metadata(none)#ff]
    let summary(a,t,k,en:false)={
      {
        set par(leading:15.2pt,spacing:15.2pt)
        ct(t,font:if en {latin-serif}else {he})
      }
      v(31.2pt)
      set text(font:if en {latin-serif}else {song},lang:if en {"en"}else {"zh"})
      set par(leading:if en {12.4pt}else {bodygap},spacing:if en {12.4pt}else {bodygap})
      text(weight:"bold",if en {[Abstract: ]}else {[摘要：]})+a
      let keys=meta.at(k,default:none)
      if has(keys) {
        par(text(weight:"bold",if en {[Keywords: ]}else {[关键词：]})+
          text(keys.replace(regex("[，,;；] *"),if en {", "}else {"；"})))
      }
    }
    if has(ab) {summary(ab,meta.title,"keywords")}
    if has(en) {if has(ab) {br()};summary(en,meta.at("title_en",default:[]),"keywords_en",en:true)}
    context if query(heading.where(outlined:true)).any(x=>x.depth<=3) {
      br()
      ct([目录])
      v(50pt)
      set par(first-line-indent:0pt,justify:false)
      show outline.entry:contents
      outline(title:none,depth:3)
    }
  }
  set page(footer-descent:27.65%,footer:folio(bf,"1"))
  [#metadata(none)#bf]
  if not has(ab) and not has(en) {ct(meta.title);v(15pt)}
  let chp=p("object_numbering")!="global"
  let obj(ch,k)=if chp and ch>0 {str(ch)+"-"+str(k)}else {str(k)}
  let from-chapter(ch)=k=>obj(ch,k)
  let title(t)=block(sticky:true,width:100%,above:0pt,below:46.2pt,ct(t))
  let conclusion(t)=t in ([结论],[结语])
  let headers=it=>context {
    let d=it.depth
    let sz=(16pt,15pt,14pt).at(d - 1,default:12pt)
    let at=it.location()
    let serial=if it.numbering==none {[]}else {[#numbering(it.numbering,..counter(heading).at(at))#h(sz)]}
    let trailing=if d==1 {46.2pt}else {12pt}
    block(width:100%,sticky:true,above:if d==1 {12pt}else {bodygap},below:trailing,{
      set par(first-line-indent:0pt,justify:false,leading:trailing,spacing:trailing)
      let t=text(font:if d < 4 {he}else {song},size:sz,top-edge:sz,weight:"regular",serial+it.body)
      if d==1 {align(center,t)}else {pad(left:if d==2 {30pt}else if d==3 {28pt}else {24pt},t)}
    })
  }
  set figure(gap:6pt)
  show figure.caption:set align(center)
  show figure.caption:set text(font:he,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:10pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set figure.caption(separator:h(21pt))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,inset:(x:4pt,y:3pt),align:center+horizon)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  show table.cell:set text(font:song,size:10.5pt,top-edge:10.5pt)
  show table.header:set text(weight:"bold")
  let stroke-done=(x,y)=>none
  show figure.where(kind:table):f=>{
    show table:it=>if it.stroke==stroke-done {it}else {context {
      let head=it.children.at(0,default:none)
      if head!=none and head.func()==table.header {
        let compose(h)=table(columns:it.columns,rows:it.rows,inset:it.inset,align:it.align,stroke:stroke-done,
          h,..it.children.slice(1),table.hline(stroke:1pt))
        let regular=compose(table.header(table.hline(stroke:1pt),..head.children,table.hline(stroke:.5pt)))
        let cap=f.caption
        if measure(block(width:160mm,regular)).height <= 237mm - (if cap==none {0pt}else {34pt}) {
          block(breakable:false,regular)
        }else {
          let source=f.location()
          let mark=context if here().page()>source.page() {block(width:100%,inset:(bottom:5pt),{
            let n=numbering(f.numbering,..counter(figure.where(kind:table)).at(source))
            align(center,text(font:he,size:10.5pt,top-edge:10.5pt, [表#n#h(21pt)#if cap!=none {cap.body}（续）]))
          })}
          compose(table.header(table.cell(colspan:it.columns.len(),inset:0pt,mark),table.hline(stroke:1pt),
            ..head.children,table.hline(stroke:.5pt),repeat:true))
        }
      }else {it}
    }}
    f
  }
  set math.equation(number-align:right+horizon)
  let flow(xs)=if xs.len()>0 {context{
    let ch=counter(heading).get().first()
    show figure.where(kind:image):set figure(numbering:from-chapter(ch),supplement:[图])
    show figure.where(kind:table):set figure(numbering:from-chapter(ch),supplement:[表])
    set math.equation(numbering:k=>[（#obj(ch,k)）],supplement:[式])
    xs.join()
  }}
  let doc=get("body")
  if has(doc) {
    show heading:headers
    let run=()
    for it in if doc.func()==[].func(){doc.children}else{(doc,)} {
      if it.func()==heading and it.depth==1 {
        flow(run)
        run=()
        if chp and not conclusion(it.body) {
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        if conclusion(it.body) {heading(numbering:none,level:1,it.body)}else {it}
      }else {run.push(it)}
    }
    flow(run)
  }
  let separate(t)={
    br()
    show heading:it=>title(it.body)
    heading(level:1,numbering:none,t)
  }
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or has(get("bibliography")) {
    separate([参考文献])
    set text(size:10.5pt,top-edge:10.5pt)
    set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
    (slots.at("bib_manual", default: none));if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:21pt)}
  }
  if named and has(get("acknowledgements")) {separate([致谢]);get("acknowledgements")}
  if has(get("appendix")) {
    br()
    {
      show heading:it=>context {
        if not query(heading).any(h=>not h.outlined and h.numbering=="A" and h.depth==1) {title(it.body)}
      }
      heading(level:1,numbering:none,[附录])
    }
    counter(heading).update(0)
    set heading(numbering:"A",outlined:false)
    show heading.where(level:1):it=>context {
      let n=counter(heading).at(it.location()).first()
      if n>1 {br()}
      title([附录#numbering("A",n)#h(16pt)#it.body])
    }
    let doc=get("appendix");let xs=if doc.func()==[].func(){doc.children}else{(doc,)};let k=xs.position(x=>x.func()==heading and x.depth==1)
    if k==none{doc}else{let p=xs.slice(0,k);let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);let a=if j==none{()}else{(p.at(j),)};let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};(a+(xs.at(k),)+intro+xs.slice(k+1)).join()}
  }
}
