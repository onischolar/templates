#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
  let s(k,d:[])={let a=slots.at(k,default:d);if a==none{d}else{a}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}
  let level=if m("degree",d:"masters")=="doctor" {[博士]}else{[硕士]}
  let title=m("title")
  let cn=zh-serif
  let boxtext(t,z:12pt,b:false,f:cn,lead:5.25pt)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b {"bold"}else{"regular"},fill:black)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    t
  }
  let put(x,y,w,t,a:left)=place(top+left,dx:x,dy:y,block(width:w,align(a,t)))
  let folio(n)=put(0pt,771pt,100%,boxtext(n,z:9pt,f:latin-serif),a:center)
  let fillline(t,centered:false)={
    let x=if has(t){boxtext(t,z:16pt,lead:3pt)}else{box(height:16pt)}
    block(width:198pt,stroke:(bottom:.75pt),inset:(bottom:2pt),
      align(if centered{center}else{left},x))
  }
  let main-outline=("研究背景及立题依据","研究目的","研究内容","研究方法","技术路线","预期结果","可行性分析","研究进度","参考文献")
  let method-outline=("资料来源","研究对象","资料收集方法","资料（整理和）分析方法","质量控制")
  let major(i,t)=boxtext([#numbering("一、",i)#t],b:true)
  set document(title:title,author:names)
  if not blind {
    page(paper:"a4",margin:0pt,header:none,footer:none)[
      #put(244.65pt,87.55pt,130.05pt,image("assets/pku-wordmark.jpg",width:130.05pt,alt:"北京大学"))
      #put(0pt,172.9pt,100%,boxtext([#level 研究生开题报告],z:36pt,b:true),a:center)
      #put(83pt,319.6pt,429pt,boxtext(title,z:22pt,lead:7pt),a:center)
      #place(top+left,dx:184.6pt,dy:454.9pt,block(width:267pt,
        grid(columns:(67.4pt,1fr),rows:auto,align:(left+top,left+top),
          ..(("姓　名",names.join("，")),("学　号",m("student-id")),("院（部）",[公共卫生学院]),("专　业",m("major")),("导　师",m("advisor")))
            .map(((k,v))=>(block(inset:(bottom:15.2pt),boxtext(k,z:16pt)),block(inset:(bottom:5pt),fillline(v,centered:k=="院（部）")))).flatten(),
          block(inset:(bottom:16.4pt),boxtext([开题委员],z:16pt)),
          block(inset:(bottom:6pt),fillline(m("committee-1"))),
          [],
          block(inset:(bottom:16.5pt),fillline(m("committee-2"))),
          [],
          block(inset:(bottom:18pt),fillline(m("committee-3"))),
          [],
          fillline(m("committee-4")),
        )))
      #folio([1])
    ]
  }
  let first=if blind {1}else{2}
  page(paper:"a4",margin:0pt,header:none,footer:none)[
    #if not blind {
      put(153.1pt,80.5pt,370pt,boxtext([开题日期：#m("date")],z:16pt))
      put(153.1pt,111.7pt,370pt,boxtext([开题地点：#m("venue")],z:16pt))
    }
    #put(0pt,159.3pt,100%,boxtext([目　　录],z:14pt,b:true),a:center)
    #for (i,y) in (241.9pt,293.4pt,344.9pt,395.9pt).enumerate() {
      put(90.1pt,y - 12pt,411pt,major(i+1,main-outline.at(i)))
    }
    #for (i,y) in (430.4pt,464.9pt,499.4pt,533.9pt,568.4pt).enumerate() {
      put(132.1pt,y - 12pt,26pt,boxtext([#(i+1).]))
      put(153.1pt,y - 12pt,350pt,boxtext(method-outline.at(i)))
    }
    #put(90.1pt,590.9pt,411pt,major(5,main-outline.at(4)))
    #folio(str(first))
  ]
  page(paper:"a4",margin:0pt,header:none,footer:none)[
    #for (i,y) in (94.2pt,145.7pt,197.2pt,248.7pt).enumerate() {
      put(90.1pt,y - 12pt,411pt,major(i+6,main-outline.at(i+5)))
    }
    #folio(str(first+1))
  ]
  set page(paper:"a4",margin:(x:90pt,y:72pt),footer-descent:12pt,footer:context align(center,boxtext(counter(page).display("1"),z:9pt,f:latin-serif)))
  counter(page).update(first+2)
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:24pt,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set heading(numbering:(..n)=>{
    let d=n.pos()
    if d.len()==1 {numbering("一、",d.first())}
    else if d.len()==2 {numbering("1.",d.last())}
    else {numbering("1.1",..d.slice(1))}
  })
  show heading: it=>context {
    let n=counter(heading).at(it.location())
    let t=if it.numbering==none{it.body}else{[#numbering(it.numbering,..n) #it.body]}
    let y=if it.level==1{0pt}else{42pt}
    block(width:100%,sticky:true,above:if it.level==1 {15pt}else{8pt},below:8pt,inset:(left:y),align(left,boxtext(t,b:it.level==1)))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image): q=>context{
    if q.placement==none {block(above:17.25pt,below:17.25pt,q)}
    else {set place(clearance:calc.max(17.25pt,place.clearance.to-absolute()));q}
  }
  show figure.where(kind:table):set block(above:17.25pt,below:17.25pt,breakable:true)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show table.cell:set text(font:cn,size:10.5pt)
  if blind {block(width:100%,sticky:true,below:11pt,align(center,boxtext(title,z:22pt,b:true)))}
  s("body")
  if has(s("bibliography")) {
    heading(numbering:none,[九、参考文献])
    render-bib(s("bibliography"),size:10.5pt,leading:6.75pt,entry-spacing:6.75pt)
  }
}
