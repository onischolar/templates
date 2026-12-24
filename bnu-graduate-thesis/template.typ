#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let doctor=g("doctoral",d:false)
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let hei=(..latin-serif,..zh-sans)
  let a4=(x:31.7mm,y:25.4mm)
  let m(c,n,font:hei,w:"regular")=align(center,text(c,font:font,size:n,weight:w))
  let sheet(c)=page(paper:"a4",margin:a4,header:none,footer:none,c)
  let wordmark=image("assets/wordmark.png",width:236pt)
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
  let professional=g("professional",d:false)==true
  let degree-name=if doctor{[博士]}else{[硕士]}
  let degree-type=if professional{[专业]}else{[学术]}
  let front-detail(pairs)={
    set text(font:zh-serif,size:14pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,block(width:126mm,grid(columns:(39mm,1fr),align:left,column-gutter:3mm,row-gutter:12pt,..pairs.flatten())))
  }
  let fields=(( [作　　者：],author),([学　　号：],g("student_id")),([导师姓名、职称：],g("supervisor")),([学科专业：],g("major")),([培养单位：],g("school")),([提交日期：],g("submitted")))
  let outer()={
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    v(30pt);align(center,wordmark)
    v(37pt);m([#degree-type#degree-name 研究生],26pt,w:"bold")
    v(10pt);m([学位论文],28pt,w:"bold")
    v(55pt)
    m(meta.title,18pt,w:"bold")
    v(48pt)
    if not blind{front-detail(fields)}
  }
  if not blind and g("outer_cover",d:false)==true{
    return page(paper:"a3",flipped:true,margin:0pt,header:none,footer:none,{
      grid(columns:(1fr,1fr),[],block(width:100%,inset:(x:31.7mm,y:25.4mm),outer()))
    })
  }
  if not blind{sheet(outer())}
  sheet({
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    v(20pt)
    align(center,image("assets/seal.png",width:36mm))
    v(14pt);m([北京师范大学],24pt,w:"bold")
    v(13pt);m([#degree-name 学位论文],24pt,w:"bold")
    v(39pt);m(meta.title,18pt,w:"bold");v(35pt)
    if not blind{front-detail(fields)}
  })
  if not blind and g("title_en")!=""{
    sheet({
      set text(font:latin-serif,lang:"en")
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      v(45pt);m(g("title_en"),18pt,font:latin-serif,w:"bold")
      v(30pt);m([Beijing Normal University],20pt,font:latin-serif,w:"bold")
      v(13pt)
      m(g("degree_en",d:if doctor{"Doctoral dissertation"}else{"Master’s thesis"}),17pt,font:latin-serif)
      v(40pt)
      front-detail((([Author:],g("author_en",d:author)),([Student number:],g("student_id")),([Supervisor:],g("supervisor_en")),([Discipline:],g("major_en")),([School:],g("school_en")),([Submitted:],g("submitted_en"))))
    })
  }
  if not blind and g("signed_statement")!=""{
    set page(paper:"a4",margin:a4,header:none,footer:none)
    oni-embed-pdf-pages(g("signed_statement"),pages:(1,))
  }else if not blind{
    sheet({
      set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
      v(13pt);m([北京师范大学学位论文原创性声明],16pt,font:zh-serif,w:"bold")
      v(19pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。本人恪守学术道德和学术规范，杜绝抄袭，篡改，伪造等学术不端行为及代买，买卖论文等造假行为。所有引用或参考内容均已标明出处。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(27pt);[学位论文作者签名：　　　　　　　　日期：　　年　　月　　日]
      v(53pt);m([学位论文使用授权书],16pt,font:zh-serif,w:"bold");v(17pt)
      [学位论文作者完全了解北京师范大学有关保存和使用学位论文的规定，即：学校有权保存并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。保密的学位论文在解密后适用于本授权书。]
      v(27pt);[本人签名：　　　　　　　　　日期：];parbreak();[导师签名：　　　　　　　　　日期：]
    })
  }
  let mark(c)=[#metadata(c)<water-section>]
  let mark-end=[#metadata(none)<water-end>]
  let filler(p)=false
  let head=context {
    let current=query(<water-section>).filter(x=>x.location().page()<=here().page())
    if current.len()>0 and not filler(here().page()) {m(current.last().value,9pt,font:zh-serif);v(3.5pt);line(length:100%,stroke:.5pt)}
  }
  let foot(n)=context if not filler(here().page()) {m(counter(page).display(n),9pt,font:latin-serif)}
  set page(paper:"a4",margin:a4,header:head,footer:foot("I"),numbering:"I")
  counter(page).update(1)
  show heading:set text(font:hei,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:24pt,below:18pt)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:2):set block(above:24pt,below:6pt)
  show heading.where(level:3):set text(size:14pt)
  let sec(c,b,recto:false,list:true)={
    pagebreak(weak:true,to:none);mark(c)
    heading(c,numbering:none,outlined:list);b
  }
  let key(k,ws,en:false)=if ws.len()>0 {
    v(if en{36pt}else{20pt})
    block({set par(first-line-indent:0pt);text(k,font:if en{latin-serif}else{zh-sans},weight:"bold")
      h(5pt);(if en{ws.map(v=>upper(v.slice(0,1))+v.slice(1))}else{ws}).join(if en{", "}else{"，"})})
  }
  if "abstract" in slots {
    pagebreak(weak:true);mark([摘　要])
    m(meta.title,16pt,w:"bold");v(20pt)
    m([摘　要],15pt,w:"bold");v(20pt);slots.abstract;key([关键词：],meta.keywords_list);mark-end
  }
  if "abstract-en" in slots {
    pagebreak(weak:true);mark([ABSTRACT])
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:(amount:4*0.5em,all:true))
    show heading:set text(font:latin-serif,size:14pt)
    if g("title_en")!="" {m(upper(g("title_en")),16pt,font:latin-serif,w:"bold")}
    v(54pt);m([ABSTRACT],14pt,font:latin-serif,w:"bold");v(36pt);slots.at("abstract-en")
    key([KEY WORDS:],meta.keywords_en_list,en:true);mark-end
  }
  {
    show outline.entry:set par(first-line-indent:0pt,leading:7pt)
    pagebreak(weak:true);mark([目　录]);m([目　录],18pt,w:"bold");v(18pt)
    show outline.entry:set text(font:zh-serif,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:4,indent:1em);mark-end
  }
  if g("figures_and_tables",d:false) {
    sec([图目录],outline(target:figure.where(kind:image),title:none),list:false)
    sec([表目录],outline(target:figure.where(kind:table),title:none),list:false)
  }
  if "symbols" in slots {sec([主要符号对照表],slots.symbols,list:false)}
  pagebreak(weak:true)
  set page(footer:foot("1"),numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  let chinesenum=g("chinese_levels",d:false)==true
  set heading(numbering:(..coords)=>{
    let ns=coords.pos()
    if not chinesenum{numbering("1.1",..ns)}
    else if ns.len()==2{[第#numbering("一",ns.last())节]}else if ns.len()==3{numbering("一、",ns.last())}else{[（#numbering("一",ns.last())）]}
  })
  if chinesenum{show heading.where(level:2):set align(center)}
  set footnote(numbering:n=>context {
    let current=query(footnote).filter(x=>x.location().page()==here().page())
    let first=if current.len()==0 {n}else{counter(footnote).at(current.first().location()).first()}
    numbering("①",calc.max(1,n - first + 1))
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1.2pt,spacing:1.2pt,justify:true)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set block(above:6pt,below:6pt)
  show figure.caption.where(kind:table):set block(sticky:true)
  show figure.where(kind:image): f=>{show figure.caption:set block(below:12pt);f}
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
      heading(x.body,numbering:(..nums)=>[#if chinesenum{[第#numbering("一",i)章]}else{[第#i#[]章]}#h(1em)])
    } else {run.push(x)}
  }
  chapter(calc.max(1,i),run)
  if slots.bibliography!=none and slots.bibliography!=[] {
    sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt))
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
  if g("subject_index")!=""{sec([索引],g("subject_index").split("\n").filter(x=>x!="").map(x=>[ #x ]).join(parbreak()))}
  if not blind and "publications" in slots {sec([攻读学位期间取得的学位论文相关成果],{set text(size:10.5pt);set par(leading:5.5pt,spacing:5.5pt);slots.publications})}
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
