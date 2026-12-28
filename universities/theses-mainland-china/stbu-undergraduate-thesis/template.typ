#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)}else {()}
  let present(v)=v not in (none,"",[],[ ])
  let param(k,private:false)={
    let v=meta.at(k,default:none)
    if v==none or (private and not named) {""}else {str(v)}
  }
  let get(k)=slots.at(k,default:none)
  let next()=pagebreak(weak:true)
  let school=[四川工商学院]
  let institution=param("college",private:true)
  let art=param("heading_track")!="stem"
  let ptbody=12pt
  let leading=21.03pt
  let dims=(top:25mm,bottom:25mm,left:30mm,right:30mm)
  let fi=24pt
  let c(t,s,f:zh-sans,w:"regular")=align(center,text(font:f,size:s,top-edge:s,weight:w,t))
  let part(t)=block(sticky:true,above:0pt,below:10pt,text(font:zh-sans,size:14pt,top-edge:14pt,t))
  let linebox(v,w:110pt)=box(width:w,stroke:(bottom:0.4pt),align(center,v))
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:dims,header:none,footer:none)
  set text(font:zh-serif,size:ptbody,top-edge:ptbody,bottom-edge:0pt,lang:"zh")
  set par(leading:leading,spacing:leading,justify:true,first-line-indent:(amount:fi,all:true))
  if named {
    {
      set page(margin:(top:25mm,bottom:18mm,left:30mm,right:30mm))
      set par(first-line-indent:0pt,spacing:5pt,leading:5pt,justify:false)
      align(center,image("stbu-emblem.png",width:117.05pt))
      v(19pt)
      c(school,36pt,f:zh-kai,w:"bold")
      v(22pt)
      c([本科毕业论文（设计）],26pt,f:zh-serif,w:"bold")
      v(24pt)
      c(meta.title,18pt,f:zh-serif,w:"bold")
      if param("subtitle")!="" {
        v(4pt)
        c([—#param("subtitle")],16pt,f:zh-serif,w:"bold")
      }
      let second=param("second_supervisor",private:true)
      let fields=(
        ([学生姓名],authors.join("、")),([学　　号],param("student_id",private:true)),
        ([所在学院],institution),([专业名称],param("major",private:true)),
        ([年　　级],param("cohort",private:true)),([指导教师],param("supervisor",private:true)),
      ) + if second!="" {(([第二导师],second),)}else {()}
      let lines=fields.map(x=>(
        x.first(),
        block(width:100%,stroke:(bottom:0.4pt),align(center,x.last()))
      )).flatten().map(x=>text(size:15pt,x))
      let layout(gap)=align(center,block(width:380pt,grid(columns:(65pt,1fr),align:(left,center),row-gutter:gap,..lines)))
      let date=param("cover_date",private:true)
      context {
        let gap=if second=="" {30pt}else {26pt}
        let h0=measure(layout(gap)).height
        let y=here().position().y
        let after=if second=="" {60pt}else {51pt}
        let target=841.89pt - 18mm - 66pt - y
        let excess=calc.max(0pt,h0 + after - target)
        let adjusted=calc.max(7pt,gap - excess/calc.max(1,fields.len() - 1))
        v(calc.max(8pt,after - calc.max(0pt,excess - (gap - adjusted) * (fields.len() - 1))))
        layout(adjusted)
      }
      v(18pt)
      c(school,15pt,f:zh-serif)
      if date!="" {v(10pt);c(date,15pt,f:zh-serif)}
    }
    next()
    {
      set par(leading:24.6pt,spacing:24.6pt,first-line-indent:(amount:22pt,all:true))
      set text(size:14pt,top-edge:14pt)
      v(32pt)
      c([学位论文原创性声明],22pt,f:zh-serif)
      v(58pt)
      [郑重声明：所呈交的学位论文《#meta.title》，是本人在导师的指导下，独立进行研究取得的成果。除文中已经注明引用的内容外，本论文不包含个人或集体已经发表或撰写过的作品成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果，并承诺因本声明而产生的法律结果由本人承担。]
      v(55pt)
      block(inset:(left:28pt),[学位论文作者：#linebox([])])
      v(32pt)
      block(inset:(left:28pt),[日期：#linebox([],w:35pt)年#linebox([],w:25pt)月#linebox([],w:25pt)日])
    }
    next()
    {
      set par(leading:24.6pt,spacing:24.6pt,first-line-indent:(amount:22pt,all:true),justify:true)
      set text(size:14pt,top-edge:14pt)
      v(45pt)
      c([学位论文版权使用授权书],22pt,f:zh-serif)
      v(58pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权 #school 将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      v(39pt)
      {set par(first-line-indent:0pt); [本学位论文属于]}
      let state=param("security_class",private:true)
      let choice(mark)=box(width:8pt,height:8pt,stroke:0.5pt,baseline:0.1em,align(center+horizon,text(font:latin-serif,size:7pt,if mark {"✓"}else {""})))
      let year=if state=="secret" {param("security_year",private:true)}else {""}
      [保　密#choice(state=="secret")，在#linebox(year,w:34pt)年解密后适用本授权书。]
      par[不保密#choice(state=="public")。]
      v(57pt)
      grid(columns:(1fr,1fr),align:center,
        [学位论文作者签名：#linebox([],w:65pt)],[指导教师签名：#linebox([],w:65pt)])
      v(32pt)
      grid(columns:(1fr,1fr),align:center,[日期：　　年　月　日],[日期：　　年　月　日])
    }
  }
  let fstart=<stbu-r-start>
  let bstart=<stbu-ar-start>
  let header()=block(width:100%,height:65pt,above:0pt,below:0pt,{
    place(top+center,dy:41.63pt,text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,[四川工商学院本科毕业论文（设计）]))
    place(top+left,dy:57.13pt,line(length:100%,stroke:0.25pt))
  })
  let folio(la,format)=context {
    let start=query(la).first().location().page()
    let n=here().page() - start + 1
    if n>0 {c(numbering(format,n),10.5pt,f:zh-serif)}
  }
  let abs=get("abstract")
  let eng=get("abstract-en")
  let short-main=not present(abs) and not present(eng)
  let intro-name(b)=b == [前言] or b == [引言] or b == [绪论] or b == [概述]
  let first-head()=query(heading).filter(h=>h.numbering!=none and h.depth==1).at(0,default:none)
  context {
  let first=first-head()
  let intro=first!=none and intro-name(first.body)
  let adjust(..args) = {
    let ns=args.pos()
    let value=ns.last()
    if ns.len()<=3 and not art {
      if not (intro and ns.len()==1 and value==1) {
        let out=if intro { (ns.first() - 1,) + ns.slice(1) }else {ns}
        numbering("1.1",..out)
      }else {""}
    }else if ns.len()==1 {
      if not intro or value>1 {numbering("一、",if intro {value - 1}else {value})}else {""}
    }else if ns.len()==2 {numbering("（一）",value)}
    else if ns.len()==3 {numbering("1.",value)}
    else if ns.len()==4 {numbering("（1）",value)}
    else if value<=20 {str.from-unicode(0x2460+value - 1)}
    else {numbering("（1）",value)}
  }
  set heading(numbering:adjust)
  let row(el)=context {
    let at=el.location()
    let start=query(bstart).first().location().page()
    let num=at.page() - start + 1
    let ns=counter(heading).at(at)
    let ind=if el.depth>1 {(el.depth - 1)*12pt}else {0pt}
    let pre=if el.numbering==none or (el.depth==1 and ns.first()==1 and intro-name(el.body)) {[]}
      else {[#numbering(el.numbering,..ns)#h(4pt)]}
    block(width:100%,above:0pt,below:leading,link(at,[
      #h(ind)#pre#el.body#box(width:1fr,repeat([.],gap:1pt))#num
    ]))
  }
  if not short-main {
    set page(margin:(..dims,left:25mm,right:25mm),header-ascent:0%,footer-descent:14%,header:header(),footer:folio(fstart,"I"))
    [#metadata(none)#fstart]
    if present(abs) {
      {
        set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
        c([#meta.title#if param("subtitle")!="" {linebreak();[——#param("subtitle")]}],16pt)
      }
      if named and (authors.len()>0 or param("supervisor",private:true)!="") {
        v(23pt)
        align(center,[#if authors.len()>0 {text(font:zh-sans,size:14pt,[学生：]);authors.join("、")} #if param("supervisor",private:true)!="" {text(font:zh-sans,size:14pt,[指导教师：]);param("supervisor",private:true)}])
      }
      v(25pt)
      {
        set par(first-line-indent:0pt)
        text(font:zh-sans,size:14pt,[摘要：])+abs
        if present(meta.at("keywords",default:none)) {
          v(leading)
          text(font:zh-sans,size:14pt,[关键词：])+text(meta.keywords.replace(regex("[，,;；] *"),"；"))
        }
      }
    }
    if present(eng) {
      if present(abs) {next()}
      if present(meta.at("title_en",default:none)) or param("subtitle_en")!="" {
        set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
        c([#meta.at("title_en",default:"")#if param("subtitle_en")!="" {if present(meta.at("title_en",default:none)) {linebreak()};[—#param("subtitle_en")]}],16pt,f:latin-serif,w:"bold")
      }
      v(25pt)
      set text(font:latin-serif,lang:"en")
      set par(first-line-indent:0pt,leading:12.5pt,spacing:12.5pt)
      text(size:14pt,weight:"bold",[Abstract: ])+eng
      if present(meta.at("keywords_en",default:none)) {
        v(12.5pt)
        text(size:14pt,weight:"bold",[Keywords: ])+text(meta.keywords_en.replace(regex("[，,;；] *"),"; "))
      }
    }
    context if query(heading.where(outlined:true)).any(x=>x.depth<=3) {
      next()
      c([目　录],16pt)
      v(16pt)
      set par(first-line-indent:0pt,justify:false)
      show outline.entry: it=>row(it.element)
      outline(title:none,depth:3)
    }
  }
  set page(margin:dims,header-ascent:0%,footer-descent:14%,header:header(),footer:folio(bstart,"1"))
  [#metadata(none)#bstart]
  c(meta.title,16pt)
  if param("subtitle")!="" {v(10pt);c([—#param("subtitle")],16pt)}
  v(15pt)
  show footnote: set text(size:14pt,font:zh-serif)
  show footnote.entry: set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show footnote.entry: set par(first-line-indent:21pt,leading:5pt,spacing:5pt)
  set footnote.entry(separator:line(length:100pt,stroke:0.5pt))
  set math.equation(numbering:"（1）")
  set figure.caption(separator:[#h(0.5em)])
  show figure.caption: set text(font:zh-sans,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):it=>block(above:leading,below:leading,it)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:leading,below:leading)
  set table(stroke:none)
  show table.cell: set par(first-line-indent:0pt)
  show table: it=>{
    let head=it.children.at(0,default:none)
    if head!=none and head.func()==table.header and not it.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:it.columns,rows:it.rows,inset:it.inset,align:it.align,stroke:none,
        table.header(table.hline(stroke:1.5pt),..head.children,table.hline(stroke:1pt)),
        ..it.children.slice(1),table.hline(stroke:1.5pt))
    }else {it}
  }
  let body=get("body")
  if present(body) {
    show heading: it=>context {
      let n=counter(heading).at(it.location()).first()
      let first=it.depth==1 and n<=1
      let s=if it.depth==1 {14pt}else {12pt}
      let f=if it.depth==1 {zh-sans}else {zh-serif}
      let trail=if it.depth==1 and not first {33.03pt}else if it.depth==1 {0pt}else {leading}
      block(sticky:true,above:trail,below:leading,inset:(left:if it.depth>=4 or (art and it.depth==3) {fi}else {0pt}),{
        set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
        let marker=if first and intro-name(it.body) {[]}else {[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.35em)]}
        text(font:f,size:s,top-edge:s,weight:"regular",marker+it.body)
      })
    }
    body
  }
  let special(t)={
    next()
    show heading: it=>part(it.body)
    heading(level:1,numbering:none,t)
  }
  let refs=slots.at("bib_entries",default:())
  if slots.bibliography not in (none,[],[ ]) {
    special([参考文献])
    set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
    slots.at("bib_manual",default:none);if refs.len()>0{oni-bib-default(entries:refs)}
  }
  if named and present(get("acknowledgements")) {
    special([致谢])
    get("acknowledgements")
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if present(get("appendix")){pagebreak(weak:true);render-appendix(get("appendix"))}
  }
}
