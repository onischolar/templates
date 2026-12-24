#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let doctor=g("doctoral",d:false)
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let hei=latin-serif.slice(0,5)+zh-sans.slice(3)
  let a4=(left:25mm,right:20mm,top:25mm,bottom:20mm)
  let m(c,n,font:hei,w:"regular")=align(center,text(c,font:font,size:n,weight:w))
  let sheet(c)=page(paper:"a4",margin:a4,header:none,footer:none,c)
  let wordmark=image("assets/wordmark.png",width:244.55pt)
  set document(title:meta.title,author:if blind {()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  if not blind and doctor and g("spine_only",d:false) and g("spine_width_mm",d:0)>0 {
    let size=g("spine_width_mm")*1mm
    let lines=(str(meta.title),author,"北京师范大学").filter(x=>x!="")
    let font-size=12pt
    return page(width:size,height:297mm,margin:(x:0pt,y:30mm),align(center+horizon,text(font:hei,size:font-size,
      stack(spacing:3*font-size,..lines.map(x=>stack(spacing:0pt,..x.clusters()))))))
  }
  sheet({
    set text(top-edge:.86em,bottom-edge:.2em)
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    align(center,wordmark)
    v(42pt);m(if doctor {[学术博士研究生]}else{[学术硕士研究生]},28pt,w:"bold")
    v(21pt);m([学位论文],28pt,w:"bold")
    v(.95fr)
    text([论文题目：#meta.title],size:18pt,font:hei,weight:"bold")
    v(.45fr)
    if not blind {
      let f=(("作　　者",author),("导　　师",g("supervisor")),("培养单位","水科学研究院"),
        ("学　　号",g("student_id")),("学科专业",g("major")),("完成日期",g("submitted"))).filter(x=>x.last()!="")
      pad(left:98.8pt,block(width:106mm,text(size:16pt,
        grid(columns:(109.8pt,1fr),align:left+top,row-gutter:8pt,..f.map(((k,v))=>(box([#k：]),v)).flatten()))))
    }
    v(.9fr)
  })
  sheet([])
  sheet({
    set text(font:latin-serif,size:16pt,top-edge:.85em,bottom-edge:.15em)
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    let en(c,n,w:"regular")=m(c,n,font:latin-serif,w:w)
    v(8pt)
    if g("title_en")!="" {en(g("title_en"),22pt,w:"bold")}
    v(1.1fr)
    en(emph([Dissertation submitted to]),16pt)
    en([Beijing Normal University],18pt,w:"bold")
    v(20pt);en(emph([In Partial Fulfillment of the Requirement for the Degree of]),16pt)
    if g("degree_en")!="" {en(g("degree_en"),18pt,w:"bold")}
    if not blind {
      if g("author_en")!="" {v(19pt);en(emph([By]),16pt);en(g("author_en"),18pt,w:"bold")}
      if g("supervisor_en")!="" {v(19pt);en(emph([Instructed by]),16pt);en(g("supervisor_en"),18pt,w:"bold")}
    }
    v(1.4fr)
    en([College of Water Sciences, Beijing Normal University],16pt)
    if not blind and g("submitted_en")!="" {v(10pt);en(g("submitted_en"),16pt)}
    v(10pt)
  })
  sheet([])
  if not blind and g("signed_statement")!="" {
    set page(paper:"a4",margin:a4)
    oni-embed-pdf-pages(g("signed_statement"),pages:(1,))
  } else {
    sheet({
      v(20pt);m([北京师范大学学位论文原创性声明],16pt,font:zh-serif,w:"bold")
      v(19pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。本人恪守学术道德和学术规范，杜绝抄袭，篡改，伪造等学术不端行为及代买，买卖论文等造假行为。所有引用或参考内容均已标明出处。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(33pt);[学位论文作者签名：　　　　　　　　日期：　　年　　月　　日]
      v(40pt);m([学位论文使用授权书],16pt,font:zh-serif,w:"bold");v(18pt)
      [学位论文作者完全了解北京师范大学有关保存和使用学位论文的规定，即：学校有权保存并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。保密的学位论文在解密后适用于本授权书。]
      v(34pt);[本人签名：　　　　　　　　　日期：];parbreak();[导师签名：　　　　　　　　　日期：]
    })
  }
  sheet([])
  let mark(c)=[#metadata(c)<water-section>]
  let mark-end=[#metadata(none)<water-end>]
  let filler(p)=calc.even(p) and query(<water-end>).any(x=>x.location().page()==p - 1) and not query(<water-section>).any(x=>x.location().page()==p)
  let head=context {
    let current=query(<water-section>).filter(x=>x.location().page()<=here().page())
    if current.len()>0 and not filler(here().page()) {m(current.last().value,9pt,font:zh-serif);v(3.5pt);line(length:100%,stroke:.5pt)}
  }
  let foot(n)=context if not filler(here().page()) {m(counter(page).display(n),9pt,font:latin-serif)}
  set page(paper:"a4",margin:(inside:25mm,outside:20mm,top:25mm,bottom:20mm),header:head,footer:foot("I"),numbering:"I")
  counter(page).update(1)
  show heading:set text(font:hei,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading:set block(sticky:true,above:13pt,below:13pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:3):set text(size:14pt)
  let sec(c,b,recto:false,list:true)={
    pagebreak(weak:true,to:if recto{"odd"}else{none});mark(c)
    heading(c,numbering:none,outlined:list);b
  }
  let key(k,ws,en:false)=if ws.len()>0 {
    v(if en{28pt}else{12pt})
    block({set par(first-line-indent:0pt);text(k,font:if en{latin-serif}else{zh-sans},weight:"bold")
      h(5pt);ws.join(if en{", "}else{"，"})})
  }
  if "abstract" in slots {
    pagebreak(weak:true,to:"odd");mark([摘　要])
    m(meta.title,16pt,w:"bold");v(15pt)
    heading(numbering:none,outlined:false,[摘　要]);slots.abstract;key([关键词：],meta.keywords_list);mark-end
  }
  if "abstract-en" in slots {
    pagebreak(weak:true,to:"odd");mark([ABSTRACT])
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:(amount:4*0.5em,all:true))
    show heading:set text(font:latin-serif,size:14pt)
    if g("title_en")!="" {m(upper(g("title_en")),16pt,font:latin-serif,w:"bold")}
    v(13pt);heading(numbering:none,outlined:false,[ABSTRACT]);slots.at("abstract-en")
    key([KEY WORDS:],meta.keywords_en_list,en:true);mark-end
  }
  {
    show outline.entry:set par(first-line-indent:0pt,leading:7pt)
    sec([目　录],{outline(title:none,depth:3,indent:1em);mark-end},recto:true,list:false)
  }
  if g("figures_and_tables",d:false) {
    sec([图目录],outline(target:figure.where(kind:image),title:none),list:false)
    sec([表目录],outline(target:figure.where(kind:table),title:none),list:false)
  }
  if "symbols" in slots {sec([符号说明],slots.symbols,list:false)}
  pagebreak(weak:true,to:"odd")
  set page(footer:foot("1"),numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set heading(numbering:"1.1")
  set footnote(numbering:n=>context {
    let current=query(footnote).filter(x=>x.location().page()==here().page())
    let first=if current.len()==0 {n}else{counter(footnote).at(current.first().location()).first()}
    numbering("①",calc.max(1,n - first + 1))
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1.2pt,spacing:1.2pt,justify:true)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show table:set text(font:zh-serif,size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(align:center+horizon,stroke:none)
  show figure.where(kind:table):fig=>{
    show table:t=>{
      let h=t.children.first()
      if h.func()==table.header and not t.children.any(x=>x.func()==table.hline) {
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    fig
  }
  show figure.where(kind:image):fig=>{
    show regex("\(([a-z])\)"): x=>[（#x.text.slice(1,-1)）]
    fig
  }
  let doc=slots.body
  let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
  let chapter(i,b)={
    set math.equation(supplement:[式],numbering:n=>[（#numbering("1-1",i,n)）])
    b.join()
  }
  let run=();let i=0
  for x in xs {
    if x.func()==heading and x.depth==1 and x.at("outlined",default:true) {
      chapter(calc.max(1,i),run);run=();i+=1
      pagebreak(weak:true);counter(math.equation).update(0)
      mark([第#i#[]章　#x.body])
      heading(x.body,numbering:(..nums)=>[第#i#[]章])
    } else {run.push(x)}
  }
  chapter(calc.max(1,i),run)
  if slots.bibliography!=none and slots.bibliography!=[] {
    sec([参考文献],render-bib(slots.bibliography,size:10pt,leading:1.5pt,entry-spacing:1.5pt))
  }
  if "appendix" in slots {sec([附　录],{
    let aa=slots.appendix
    let children=if aa.has("children"){aa.children}else{(aa,)}
    let curr=0
    let run=()
    let parte(i,group)={
      let f(n)=numbering("A1",i,n)
      show figure.where(kind:image):set figure(numbering:f)
      show figure.where(kind:table):set figure(numbering:f)
      set math.equation(numbering:n=>[（#f(n)）])
      group.join()
    }
    for e in children{
      if e.func()==heading and e.depth==1 and e.at("outlined",default:true){
        parte(calc.max(1,curr),run);run=();curr+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        heading([#e.body],numbering:(..nums)=>[附录 #numbering("A",curr)])
      }else{run.push(e)}
    }
    parte(calc.max(1,curr),run)
  })}
  if not blind and "publications" in slots {sec([攻读学位期间取得的学术成果],slots.publications)}
  if not blind and "acknowledgements" in slots {sec([致　谢],slots.acknowledgements)}
  if not blind and g("committee_pdf")!=""{
    pagebreak(weak:true);oni-embed-pdf-pages(g("committee_pdf"),pages:(1,))
  }else if not blind and g("committee")!=""{
    show heading: it => if it.body==[答辩委员会名单]{m(it.body,16pt,w:"bold")}else{it}
    sec([答辩委员会名单],{
      show table:set text(font:zh-serif,size:12pt)
      set text(font:zh-serif,size:12pt)
      let rows=g("committee").split("\n").filter(x=>x!="").map(x=>x.split(regex("[｜|]")))
      table(columns:(.8fr,.9fr,2.1fr,.9fr,1.4fr),align:left,table.header([职务],[姓名],[工作单位],[职称],[导师类型]),..rows.map(r=>(..r,..range(calc.max(0,5-r.len())).map(_=>"")).slice(0,5)).flatten())
    })
  }
}
