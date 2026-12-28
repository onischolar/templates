#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.at("is_blind", default:false)
  let names = if blind { () } else { meta.authors.map(a=>a.name) }
  let get(k) = meta.at(k,default:"")
  let pv(k) = if blind { "" } else { get(k) }
  let use(k) = { let x=slots.at(k,default:[]); if x == none {[]} else {x} }
  let cent(c, s:14pt, f:zh-sans) = block(width:100%,above:0pt,below:0pt,sticky:true,align(center,text(font:f,size:s,weight:"bold",c)))
  let front-base=10.5pt*1.25
  let front-gap=front-base - 10.5pt
  let cut() = pagebreak(weak:true)
  let row(k, c, w:270pt) = grid(columns:(83pt,1fr),align:bottom,text(font:zh-sans,size:16pt,weight:"bold",k),
    block(width:w,above:0pt,below:0pt,stroke:(bottom:.6pt),text(size:16pt,c)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:2.8cm,header:none,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:2em,all:true))
  {
    set par(justify:false,first-line-indent:0pt)
    place(top+left,dx:-3.2pt,dy:-5.7pt,image("emblem.jpeg",width:96.75pt,height:91.55pt))
    pad(left:230.6pt,table(columns:(104pt,110pt),stroke:.5pt,inset:7pt,align:center,
      text(font:zh-sans,size:16pt,weight:"bold")[学校代码],text(size:18pt,weight:"bold")[10672],
      text(font:zh-sans,size:16pt,weight:"bold")[编　　号],text(size:16pt,pv("student_id"))))
    v(87pt)
    cent([贵州民族大学],s:36pt);v(42pt);cent([毕业论文],s:22pt);v(52pt)
    grid(columns:(65pt,1fr),align:bottom,text(font:zh-sans,size:18pt,weight:"bold")[题 目：],
      block(width:100%,above:0pt,below:0pt,stroke:(bottom:.6pt),text(size:18pt,weight:"bold",meta.title)))
    v(24pt)
    pad(left:50pt,{
      for (k,c) in (([学　　院：],get("department")),([学生姓名：],names.join("、")),([学　　号：],pv("student_id")),([年　　级：],get("grade")),([专　　业：],get("major"))) {row(k,c);v(8pt)}
      grid(columns:(83pt,133pt,47pt,1fr),align:bottom,text(font:zh-sans,size:16pt,weight:"bold")[指导教师：],
        block(stroke:(bottom:.6pt),width:128pt,above:0pt,below:0pt,text(size:16pt,pv("supervisor"))),
        text(font:zh-sans,size:16pt,weight:"bold")[职称：],block(stroke:(bottom:.6pt),width:78pt,above:0pt,below:0pt,text(size:16pt,pv("title_rank"))))
      v(8pt);row([完成时间：],get("finished"))
    })
    v(1fr);cent([中国·贵州·贵阳],s:18pt);v(27pt)
  }
  if not blind {
    cut()
    set heading(numbering:none)
    {
      set text(font:zh-sans)
      set par(leading:34.8pt,spacing:34.8pt,first-line-indent:(amount:2em,all:true))
      block(width:100%,above:0pt,below:0pt,text(size:14pt,weight:"bold")[成果声明])
      v(60pt)
      [本人的毕业论文是在贵州民族大学#get("department") #pv("supervisor")老师的指导下独立撰写并完成的。毕业论文没有剽窃、抄袭、造假等违反学术道德、学术规范和侵权行为，除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]
      v(36pt)
      align(right)[论文作者签名：　　　　　　　　　]
      align(right)[日期：　　　　　年　　　月　　　日]
    }
  }
  cut()
  cent([目　录]);v(front-base)
  {
    set text(size:10.5pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:front-gap,spacing:front-gap,first-line-indent:0pt)
    outline(title:none,depth:3)
  }
  cut()
  set page(footer:context align(center,text(size:9pt,counter(page).display("1"))))
  counter(page).update(1)
  let mark(c) = heading(level:1,numbering:none,outlined:true,c)
  let regular(c, label, keywords, kl, title, f, ts) = {
    set text(font:f,size:10.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:front-gap,spacing:front-gap)
    if title != "" {cent(title,s:ts,f:if ts == 18pt{zh-sans}else{f});v(front-base)}
    show heading:it=>text(font:if ts == 18pt{zh-sans}else{f},size:14pt,weight:"bold",it.body)
    mark(label); text(size:14pt,weight:"bold")[:];h(.4em);c
    if keywords.len() > 0 {v(front-base);text(font:if ts == 18pt{zh-sans}else{f},size:14pt,weight:"bold",kl);h(.3em);keywords.join("；")}
  }
  let zh=use("abstract")
  let en=use("abstract-en")
  if zh != [] { regular(zh,[摘　要],meta.keywords_list,[关键词：],meta.title,zh-serif,18pt);cut() }
  if en != [] { regular(en,[Abstract],meta.keywords_en_list,[Key words:],get("english_title"),latin-serif,16pt);cut() }
  counter(heading).update(0)
  set heading(numbering:"1.1")
  show heading: it=>context {
    if it.level == 1 and it.numbering != none {
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    }
    let n=if it.numbering == none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}
    let title=text(font:zh-sans,size:if it.level == 1{14pt}else{12pt},weight:"bold",n+it.body)
    block(width:100%,above:if it.level == 1{7.5pt}else{3pt},below:if it.level == 1{7.5pt}else{3pt},sticky:true,
      if it.body in ([参考文献],[致　谢]) {align(center,title)} else {title})
  }
  let num(n)=numbering("1-1",calc.max(counter(heading).get().at(0,default:1),1),n)
  let eq(n)=[（#num(n)）]
  set math.equation(numbering:eq,number-align:right+horizon)
  set super(size:9pt)
  set figure(gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:num)
  show figure.where(kind:image):set block(above:15pt,below:15pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  let no-stroke=(x,y)=>none
  show table: t=>if t.stroke == no-stroke{t}else{
    let head=t.children.find(x=>x.func()==table.header)
    if head == none { table(columns:t.columns,align:t.align,inset:t.inset,stroke:no-stroke,table.hline(stroke:1pt),..t.children,table.hline(stroke:1pt)) }
    else { table(columns:t.columns,align:t.align,inset:t.inset,stroke:no-stroke,
      table.header(table.hline(stroke:1pt),..head.children,table.hline(stroke:.75pt),repeat:true),
      ..t.children.filter(x=>x != head),table.hline(stroke:1pt)) }
  }
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {cut();mark([参考文献]);v(front-base);render-bib(slots.bibliography,size:10.5pt,leading:front-gap,entry-spacing:front-gap)}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(calc.max(1,int(get("appendix_number"))) - 1)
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
  if use("appendix")not in (none,[],[ ]){cut();render-appendix(use("appendix"))}
  if not blind and use("acknowledgements") != [] {cut();mark([致　谢]);use("acknowledgements")}
}
