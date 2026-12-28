#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let author=names.first(default:"")
  let doctoral=g("degree",d:"master")=="doctoral"
  let deg=if doctoral{[博 士 学 位 论 文]}else{[硕 士 学 位 论 文]}
  let label=if doctoral{[厦门大学博士学位论文]}else{[厦门大学硕士学位论文]}
  let color=if g("discipline",d:"stem")=="humanities"{if doctoral{rgb("#bad0ec")}else{rgb("#fff5cb")}}else{if doctoral{rgb("#e2f0fc")}else{rgb("#ebf3d9")}}
  let print=g("print_duplex",d:false)
  let next()=pagebreak(weak:true)
  let odd()=if print{[#metadata(none)<xmu-odd-end>];pagebreak(to:"odd",weak:true)}else{next()}
  let lead=8pt
  let appmode=state("xmu-appendix",false)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let section(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
  let cover()={
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:0pt)
    grid(columns:(auto,auto),align:(right,left),column-gutter:6pt,row-gutter:8pt,text(weight:"bold")[学校编码：],[10384],text(weight:"bold")[学　　号：],if blind{""}else{g("student_id")})
    v(32pt)
    centerline(image("assets/xmu-name.png",width:45mm,alt:"厦门大学校名"))
    v(8pt)
    centerline(text(font:zh-serif,size:18pt,weight:"bold",deg))
    v(12pt)
    centerline(text(font:zh-sans,size:20pt,meta.title))
    if has(g("title_en")){v(8pt);centerline(text(font:latin-serif,size:16pt,weight:"bold",g("title_en")))}
    v(16pt)
    if author!=""{centerline(text(font:zh-kai,size:16pt,weight:"bold",author))}
    v(35pt)
    align(center,block(width:80%,grid(columns:(auto,1fr),align:(right,left),column-gutter:8pt,row-gutter:10pt,
      text(weight:"bold")[指导教师姓名：],if blind{""}else{g("supervisor")},
      text(weight:"bold")[专　业　名　称：],g("major"),
      text(weight:"bold")[论文提交日期：],g("submitted"),
      text(weight:"bold")[论文答辩日期：],g("defended"),
      text(weight:"bold")[学位授予日期：],g("conferred"))))
    v(1fr)
    if has(g("date")){centerline(text(size:16pt,weight:"bold",g("date")))}
    v(42pt)
  }
  set document(title:meta.title,author:if author!=""{(author,)}else{()})
  set page(paper:"a4",margin:if print{(top:25mm,bottom:25mm,inside:30mm,outside:20mm)}else{(top:25mm,bottom:25mm,left:26mm,right:24mm)},numbering:none,header:none,footer:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN",fill:black)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:13pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:20pt,below:15pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show figure.caption:set text(font:zh-serif,size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  set figure.caption(separator:[：])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show link:set text(fill:black)
  if not blind{
    {
      set page(background:if g("colored_cover",d:false){rect(width:100%,height:100%,fill:color,stroke:none)}else{none})
      cover()
    }
    odd()
    {
      set par(leading:15pt,spacing:15pt)
      centerline(text(font:zh-strong,size:22pt,weight:"bold")[厦门大学学位论文原创性声明])
      v(25pt)
      [本人呈交的学位论文是本人在导师指导下，独立完成的研究成果。本人在论文写作中参考其他个人或集体已经发表的研究成果，均在文中以适当方式明确标明，并符合法律规范和《厦门大学研究生学术活动规范（试行）》。]
      if has(g("project")) or has(g("funding")) or has(g("laboratory")){
        parbreak()
        [另外，该学位论文为（#g("project")）课题（组）的研究成果，获得（#g("funding")）课题（组）经费或实验室的资助，在（#g("laboratory")）实验室完成。]
      }
      parbreak()
      [本人声明该学位论文不存在剽窃、抄袭等学术不端行为，并愿意承担因学术不端行为所带来的一切后果和法律责任。]
      v(35pt)
      align(right)[声明人（签名）：#h(25mm)]
      align(right)[指导教师：#h(25mm)]
      align(right)[年　月　日]
    }
    odd()
    {
      set par(leading:15pt,spacing:15pt)
      centerline(text(font:zh-strong,size:22pt,weight:"bold")[厦门大学学位论文著作权使用声明])
      v(25pt)
      [本人同意厦门大学根据《中华人民共和国学位条例暂行实施办法》等规定保留和使用此学位论文，并向主管部门或其指定机构送交学位论文（包括纸质版和电子版），允许学位论文进入厦门大学图书馆及其数据库被查阅、借阅。本人同意厦门大学将学位论文加入全国博士、硕士学位论文共建单位数据库进行检索，将学位论文的标题和摘要汇编出版，采用影印、缩印或者其它方式合理复制学位论文。]
      parbreak()
      [本学位论文属于：]
      parbreak()
      [（#if has(g("secret_until")){[√]}else{[　]}）1. 经厦门大学保密委员会审查核定的涉密学位论文，于#if has(g("secret_until")){g("secret_until")}else{[　年　月　日]}解密，解密后适用上述授权。]
      parbreak()
      [（#if has(g("secret_until")){[　]}else{[√]}）2. 不涉密，适用上述授权。]
      parbreak()
      [（请在以上相应括号内打“√”或填上相应内容。涉密学位论文应是已经厦门大学保密委员会审定过的学位论文，未经厦门大学保密委员会审定的学位论文均为公开学位论文。此声明栏不填写的，默认为公开学位论文，均适用上述授权。）]
      v(24pt)
      align(right)[声明人（签名）：#h(25mm)]
      align(right)[年　月　日]
    }
    odd()
  }
  let head= context {
    let p=here().page()
    let blank=print and query(<xmu-odd-end>).any(x=>x.location().page()+1==p) and not query(heading.where(level:1)).any(x=>x.location().page()==p)
    if not blank {
      let hs=query(heading.where(level:1)).filter(x=>x.location().page()<=p)
      let h=hs.last(default:none)
      let title=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
      let body-start=query(<xmu-body-start>).first(default:none)
      let actual=if body-start!=none and p>=body-start.location().page() and calc.even(p - body-start.location().page() + 1){label}else{title}
      centerline(text(size:10.5pt,actual))
      v(2pt)
      line(length:100%,stroke:0.5pt)
    }
  }
  set page(numbering:"I",number-align:bottom+center,header:head,header-ascent:6mm,footer:context{if not (print and query(<xmu-odd-end>).any(x=>x.location().page()+1==here().page()) and not query(heading.where(level:1)).any(x=>x.location().page()==here().page())){align(center,numbering("I",counter(page).get().first()))}})
  counter(page).update(1)
  let abstract(en:false)={
    section(if en{[Abstract]}else{[中文摘要]})
    if en{set text(font:latin-serif,lang:"en");s("abstract-en")}else{s("abstract")}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(lead);block({set par(first-line-indent:0pt);strong(if en{[Key Words: ]}else{[关键词：]});kw.join(if en{"; "}else{"；"})})}
  }
  if has(s("abstract")){abstract();odd()}
  if has(s("abstract-en")){abstract(en:true);odd()}
  section([目 录],listed:false)
  {
    show outline.entry.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
    show outline.entry.where(level:2):set text(font:zh-sans,size:12pt,weight:"bold")
    show outline.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    outline(title:none,depth:3,indent:1em)
  }
  odd()
  section([Contents],listed:false)
  {
    let translations=g("headings_en").split("\n")
    show outline.entry: e=>link(e.element.location(),context{
      let y=e.element
      let headings=query(heading).filter(h=>h.numbering!=none and h.outlined and h.level<=3)
      let idx=headings.position(h=>h.location()==y.location())
      let tr=if idx==none{""}else{translations.at(idx,default:"")}
      let alias=(([中文摘要],[Abstract in Chinese]),([Abstract],[Abstract]),([参考文献],[References]),([致谢],[Acknowledgements]))
      let found=alias.find(a=>a.first()==y.body)
      let body=if tr!=""{tr}else if found!=none{found.last()}else{y.body}
      let nums=counter(heading).at(y.location())
      let prefix=if y.numbering==none{[]}else if appmode.at(y.location()){if nums.len()==1{[Appendix #numbering("A",nums.first()) ]}else{[#numbering("A.1",..nums) ]}}else if nums.len()==1{[Chapter #nums.first() ]}else{[#numbering("1.1",..nums) ]}
      set text(font:latin-serif+zh-serif,size:if y.level==1{14pt}else{12pt},weight:if y.level<=2{"bold"}else{"regular"})
      e.indented(prefix,[#body#h(.25em)#box(width:1fr,repeat[.])#h(.25em)#e.page()])
    })
    outline(title:none,depth:3,indent:1em)
  }
  odd()
  set page(numbering:"1",header:head,footer:context{if not (print and query(<xmu-odd-end>).any(x=>x.location().page()+1==here().page()) and not query(heading.where(level:1)).any(x=>x.location().page()==here().page())){align(center,numbering("1",counter(page).get().first()))}})
  [#metadata(none)<xmu-body-start>]
  counter(page).update(1)
  counter(heading).update(0)
  let render(c,app:false)={
    set heading(numbering:(..a)=>{
      let n=a.pos()
      if n.len()==1{if app{[附录 #numbering("A",n.first()) ]}else{[第#numbering("一",n.first())章 ]}}
      else{numbering(if app{"A.1"}else{"1.1"},..n)}
    })
    show heading.where(level:1): it=>{
      pagebreak(weak:true)
      it
    }
    c
  }
  render(s("body"))
  if has(s("appendix")){
    next();counter(heading).update(0);appmode.update(true)
    let raw=s("appendix")
    let rr=if raw.has("children"){raw.children}else{(raw,)}
    if not rr.any(x=>x.func()==heading and x.depth==1){render([#heading(level:1,[附录])#raw],app:true)}else{render(raw,app:true)}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next();section([参考文献])
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:6pt,entry-spacing:6pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  if not blind and has(s("acknowledgements")){next();section([致谢]);s("acknowledgements")}
}
