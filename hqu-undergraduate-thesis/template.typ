#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind;let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let who=if names.len()>0{names.join("、")}else{""}
  let face=(..latin-serif,..zh-serif)
  let has(k)=slots.at(k,default:[])!=[]
  let children(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let body=children(slots.body)
  let br()=pagebreak(weak:true)
  let sheet=(paper:"a4",margin:(left:30mm,right:30mm,top:30mm,bottom:20mm),header:none,numbering:none)
  let fol(f)=context align(center,text(font:latin-serif,size:9pt,counter(page).display(f)))
  let centerline(c,n:16pt,f:face,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(c,size:n,font:f,weight:w)
  }))
  let section(t)=heading(t,numbering:none)
  let fnum=if g("heading_scheme") in ("1","2","3"){g("heading_scheme")}else{"4"}
  let hn(..args)={
    let n=args.pos();let d=n.len()
    if fnum=="1"{numbering(("一、","（一）","1.","（1）").at(d - 1,default:"1."),n.last())}
    else if fnum=="2"{numbering(("第一章","一、","（一）","1.").at(d - 1,default:"1."),n.last())}
    else if fnum=="3"{numbering(("第一章","第一节","一、","（一）").at(d - 1,default:"1."),n.last())}
    else if d==1{numbering("1.",n.last())}
    else if d<=3{numbering("1.1",..n)}
    else{numbering("（一）",n.last())}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  if not b{
    if p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
    if p("integrity_pdf")!=""{oni-embed-pdf-pages(p("integrity_pdf"),pages:(1,))}
    else{
      page(..sheet,footer:none,{
        v(27mm);centerline([华侨大学本科毕业论文（设计）诚信承诺书],n:20pt)
        v(73pt)
        let line(c,w)=box(width:w,stroke:(bottom:.5pt),inset:(bottom:1pt),align(center,c))
        set text(size:16pt);set par(first-line-indent:(amount:2em,all:true),leading:14pt,spacing:14pt)
        let people=if names.len()<=1 and who.clusters().len()<=8{line(who,42mm)}else{underline(who)}
        [本人（姓名）#people　学号 #line(p("student_id"),31mm)　专业 #line(g("major"),34mm)
        郑重承诺：所呈交的毕业论文（设计）（题目：#underline(meta.title)）是在指导教师指导下自主完成，
        毕业论文（设计）选题和研究内容中不存在不正当引用、抄袭、伪造、篡改、代写、买卖等行为，
        如有违规行为，本人愿意承担一切责任。]
        v(54pt);align(right,[承诺人（签名）：　　　　　　　]);v(24pt)
        align(right,[年　　月　　日　　　　])
      })
    }
  }
  let abstract(label,content,keys,lang:"zh",sep:"；")={
    set text(lang:lang,size:10.5pt)
    set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt)
    [#strong(label)#h(.45em)#content]
    if keys.len()>0{v(10.5pt);[#strong(if lang=="zh"{[关键词：]}else{[Keywords: ]})#keys.join(sep)]}
  }
  if has("abstract") or has("abstract-en"){
    set page(..sheet,footer:fol("i"),footer-descent:3mm)
    counter(page).update(1)
    if has("abstract"){
      centerline(meta.title)
      if g("subtitle")!=""{centerline(g("subtitle"),n:14pt,w:"regular")}
      if g("college")!=""{centerline(g("college"),n:12pt,w:"regular")}
      if not b and who!=""{centerline([#g("major")　#who　#p("student_id")],n:10.5pt,w:"regular")}
      v(14pt);abstract([摘要：],slots.abstract,meta.keywords_list)
      br()
    }
    if has("abstract-en"){
      if g("title_en")!=""{centerline(g("title_en"),f:latin-serif)}
      if p("author_en")!=""{centerline(p("author_en"),n:12pt,f:latin-serif,w:"regular")}
      v(14pt);abstract([Abstract:],slots.at("abstract-en"),meta.keywords_en_list,lang:"en",sep:"; ")
      br()
    }
  }
  if body.any(root){
    set page(..sheet,footer:fol("i"),footer-descent:3mm)
    centerline([目　录]);v(10pt)
    show outline.entry:e=>{
      set text(font:face,size:12pt);set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
      link(e.element.location(),e.indented(e.prefix(),[#e.body()#h(.4em)#box(width:1fr,e.fill)#h(.4em)#e.page()]))
    }
    outline(title:none,depth:3,indent:2em)
    br()
  }
  set page(..sheet,footer:fol("1"),footer-descent:3mm)
  counter(page).update(1);counter(heading).update(0)
  set heading(numbering:hn)
  show heading:it=>context{
    let d=it.level;let n=if d==1{16pt}else if d==2{14pt}else{12pt}
    let pre=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.8em)]}
    set par(first-line-indent:0pt,leading:n*.3,spacing:n*.3,justify:false)
    block(width:100%,sticky:true,above:if d==1{14pt}else{6pt},below:if d==1{12pt}else{5pt},
      align(if d==1{center}else{left},text([#pre#it.body],font:face,size:n,weight:"bold")))
  }
  set footnote(numbering:n=>if n<=20{str.from-unicode(0x245f+n)}else if n<=35{str.from-unicode(0x3250+n - 20)}else{numbering("(1)",n)})
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt)
  show table:t=>{
    let hdr=t.children.at(0,default:none)
    if hdr!=none and hdr.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.55pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(supplement:[式],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let emit(prefix,c,dot:true)={
    let n(i)=prefix+if dot{"."+str(i)}else{str(i)}
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")")
    c
  }
  let ch=0
  for x in body{
    if root(x){if ch>0{br()};ch+=1;reset()}
    emit(str(calc.max(1,ch)),x)
  }
  if slots.bibliography not in (none,[]){
    br();section([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:3.6pt,entry-spacing:3.6pt)
  }
  if has("appendix"){
    let ix=0
    let data=children(slots.appendix)
    let k=data.position(root)
    let prefix=if k!=none and k>0{data.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    if k==none{br();reset();section([附录 A])}
    for x in (if k!=none{data.slice(k)}else{data}){
      if root(x){
        br();ix+=1;reset()
        let h=heading([附录 #numbering("A",ix)　#x.body],numbering:none)
        let lab=x.at("label",default:none)
        if lab==none{h}else{[#h#lab]}
        counter(heading).update((0,0))
        if ix==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){emit("A",q,dot:false)}}
      }else if x.func()==heading{
        let alp=numbering("A",calc.max(ix,1))
        let aps(..a)={let n=a.pos().slice(1);[附 #alp#numbering("1.1",..n)]}
        let h=heading(x.body,level:calc.max(2,x.depth),numbering:aps)
        let lab=x.at("label",default:none)
        if lab==none{h}else{[#h#lab]}
      }else{emit(numbering("A",calc.max(ix,1)),x,dot:false)}
    }
  }
  if not b and has("acknowledgements"){br();section([致谢]);slots.acknowledgements}
}
