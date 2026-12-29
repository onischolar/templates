#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,default:"")={let x=meta.at(k,default:default);if x==none{default}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let blind=m("is_blind",default:false)==true
  let people=if blind{()}else{m("authors",default:())}
  let name=people.map(a=>a.at("name",default:"")).filter(has)
  let en-name=people.map(a=>a.at("name_en",default:"")).filter(has)
  let nm=if name.len() > 0{name.join("、")}else{""}
  let enm=if en-name.len() > 0{en-name.join(", ")}else{""}
  let school-en=[Sichuan International Studies University]
  let ti=m("title")
  let te=m("title_en")
  let cn=latin-serif+zh-serif
  let coord=(left:30mm,right:25mm,top:25mm,bottom:25mm)
  let tx(x,z:12pt,f:cn,b:false)=text(x,font:f,size:z,weight:if b{"bold"}else{"regular"})
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let center-en(x,z:12pt,b:false)=mid(tx(x,z:z,f:latin-serif,b:b))
  let br()=pagebreak(weak:true)
  let mark(x,l)=[#metadata(x)#l]
  let fpos=<sisu-preface>
  let bpos=<sisu-body>
  let opos=<sisu-heading>
  let people-sign(x)=plain(tx(x,z:12pt))
  let major=m("major")
  let de=m("degree_en")
  let role(lbl,value)=grid(columns:(117pt,1fr),align:(left+top,center+top),tx(lbl,z:13pt,b:true),
    block(width:100%,stroke:(bottom:.48pt),inset:(bottom:1.5pt),mid(tx(value,z:13pt,b:true))))
  let sup=m("supervisor")
  let esup=m("supervisor_en")
  let industry=m("industry_supervisor")
  let eindustry=m("industry_supervisor_en")
  let margin-cover=(left:85.2pt,right:85.2pt,top:if blind{139.6pt}else{113pt},bottom:if blind{139pt}else{53pt})
  let optional-date=[　　年　　月]
  set document(title:ti,author:name)
  set text(size:12pt,font:cn,lang:"zh",top-edge:.88em,bottom-edge:-.12em)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:24pt,all:true),justify:true)
  set page(paper:"a4",margin:coord)
  show raw.where(block:true):oni-raw-block
  page(margin:margin-cover,header:none,footer:none)[
    #set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    #if not blind{
      grid(columns:(1fr,auto,auto),row-gutter:6pt,column-gutter:13pt,
        tx([中图分类号　#m("classification")],z:10.5pt),
        tx([学校代码],z:10.5pt),tx([10650],z:10.5pt,b:true),
        tx([UDC 分类号　#m("udc")],z:10.5pt),tx([密　　级],z:10.5pt),tx(m("classification_security",default:"公开"),z:10.5pt,b:true))
      v(22pt)
    }
    #grid(columns:(82.65pt,218.15pt),column-gutter:19pt,align:(top,top),
      image("cover-emblem.png",alt:"四川外国语大学校徽",width:82.65pt),pad(top:10.4pt,image("cover-wordmark.png",alt:"四川外国语大学校名",width:218.15pt)))
    #v(11pt)
    #mid(tx([硕士学位论文],z:13pt,b:true))
    #v(if blind{.66fr}else{1fr})
    #mid(tx(ti,z:28pt,f:zh-kai,b:true))
    #if has(m("subtitle")){v(11pt);mid(tx(m("subtitle"),z:18pt,f:zh-kai,b:true))}
    #if not blind and has(nm){v(19pt);mid(tx(nm,z:16pt,b:true))}
    #v(if blind{1.34fr}else{1fr})
    #pad(left:63.8pt,right:42pt)[
      #let rows=(
        ..if blind{()}else{(([指 导 教 师：],sup),)},
        ..if blind or not has(industry){()}else{(([行 业 导 师：],industry),)},
        ([专 业 名 称：],major),([研 究 方 向：],m("research_area")),
        ([论文提交时间：],m("submission_date",default:optional-date)),([论文答辩时间：],m("defense_date",default:optional-date)),
        ([论 文 编 号：],m("review_number"))
      )
      #for (l,vv) in rows{role(l,vv);v(18pt)}
    ]
  ]
  let page-format(loc)={
    let p=loc.page()
    let a=query(fpos).first().location().page()
    let b=query(bpos).first().location().page()
    if p < b{numbering("I",p - a + 1)}else{str(p - b + 1)}
  }
  set page(footer-descent:0pt,footer:place(bottom,dy:-34pt,context block(width:100%,center-en(page-format(here()),z:10.5pt))))
  mark(none,fpos)
  {
    set text(font:latin-serif,size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:10.5pt,spacing:10.5pt)
    let en-line(x)=center-en(x,b:true)
    v(45pt)
    en-line(school-en)
    v(29pt)
    if has(te){en-line(te)}
    if has(m("subtitle_en")){v(11pt);en-line(m("subtitle_en"))}
    if not blind and has(enm){v(13pt);en-line([by#linebreak()#emph(enm)])}
    v(1fr)
    en-line([A thesis#linebreak()submitted to the Graduate School#linebreak()in partial fulfillment of the requirements for the degree of])
    if has(de){en-line(de)}
    if has(m("major_en")){v(10pt);en-line([in#linebreak()#m("major_en")])}
    if not blind and (has(esup) or has(eindustry)){
      v(12pt)
      en-line([under#linebreak()the supervision of#linebreak()#((esup,eindustry).filter(has).join(" & "))])
    }
    v(1.3fr)
    en-line([Chongqing, P. R. China])
    if has(m("date_en")){en-line(m("date_en"))}
    v(35pt)
  }
  br()
  let phase(l,z:16pt,f:zh-sans,b:true,gap:14pt)=block(width:100%,above:0pt,below:gap,sticky:true,mid(tx(l,z:z,f:f,b:b)))
  if not blind{
    pad(left:5.05pt,right:19.22pt)[
      #set par(leading:8pt,spacing:8pt,first-line-indent:(amount:27pt,all:true),justify:true)
      #let uni(z:14pt)=underline(tx([四川外国语大学],z:z,f:zh-kai,b:true))
      #v(17.5pt)
      #phase([学位论文（实践成果）独创性声明],z:18pt,f:cn,gap:48pt)
      本人声明所呈交的学位论文（实践成果）是本人在导师指导下进行的研究工作及取得的研究成果。论文（实践成果）核心思想和主要内容未使用人工智能工具代写和生成。其他有使用人工智能工具辅助的情形已添加注释说明。除了文中特别加以标注和致谢的地方外，论文（实践成果）中不包含其他人已经发表或撰写过的研究成果，也不包含为获得 #uni() 或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。
      #v(20pt)
      #pad(left:34pt,grid(columns:(192pt,1fr),people-sign([作者签名：]),people-sign([日期：　　　年　　月　　日])))
      #v(55pt)
      #phase([学位论文（实践成果）版权使用授权书],z:18pt,f:cn,gap:48pt)
      本学位论文（实践成果）作者完全了解 #uni() 有关保留、使用学位论文（实践成果）的规定：有权保留并向国家有关部门或机构送交论文（实践成果）的复印件和电子版，允许论文（实践成果）被查阅和借阅。本人授权 #uni(z:12pt) 可以将学位论文（实践成果）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文（实践成果）。

      （保密的学位论文\<实践成果\>在解密后适用本授权书）
      #v(20pt)
      #grid(columns:(219pt,1fr),row-gutter:27pt,
        pad(left:34pt,people-sign([作者签名：])),pad(left:21pt,people-sign([导师签名：])),
        people-sign([签字日期：　　　年　　月　　日]),people-sign([签字日期：　　　年　　月　　日]))
      #v(27pt)
      #grid(columns:(294pt,1fr),row-gutter:16pt,
        grid.cell(colspan:2,people-sign([学位论文（实践成果）作者毕业后去向：])),
        people-sign([工作单位：]),people-sign([电话：]),people-sign([通讯地址：]),people-sign([邮编：]))
    ]
    br()
  }
  let toc-phase(x,f:zh-sans)={
    show heading:it=>phase(it.body,f:f)
    heading(numbering:none,x)
  }
  if not blind and has(s("acknowledgements")){toc-phase([致　谢]);s("acknowledgements");br()}
  let words(k,l,eng:false)=if has(m(k)){
    plain([#tx(l,f:if eng{latin-serif}else{zh-sans},b:true)#tx(m(k),f:if eng{latin-serif}else{cn})])
  }
  if has(s("abstract")){
    phase(ti,z:18pt,f:zh-sans)
    toc-phase([摘　要])
    s("abstract")
    v(8pt)
    words("keywords",[关键词：])
    br()
  }
  if has(s("abstract-en")){
    if has(te){phase(te,z:18pt,f:latin-serif)}
    toc-phase([Abstract],f:latin-serif)
    {set text(font:latin-serif);s("abstract-en")}
    v(8pt)
    words("keywords_en",[Keywords: ],eng:true)
    br()
  }
  let prefix(it)=if it.numbering==none{[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(1em)}
  phase([目　次],z:18pt)
  {
    show outline.entry:it=>context{
      let e=it.element;let l=e.location()
      let p=query(opos).find(x=>x.value==l)
      let target=if p==none{l}else{p.location()}
      block(width:100%,above:0pt,below:10pt,plain(link(target,[
        #h((e.level - 1)*12pt)#prefix(e)#e.body#h(.4em)#box(width:1fr,repeat([.],gap:1pt))#h(.4em)#page-format(target)
      ])))
    }
    outline(title:none,depth:3)
  }
  br()
  let pub-list(k,l)=if m(k,default:false)==true{
    phase(l)
    show outline.entry:it=>context{
      let e=it.element;let l=e.location()
      block(width:100%,above:0pt,below:10pt,plain(link(l,[
        #it.prefix()#h(.5em)#if e.caption!=none{e.caption.body}#h(.4em)#box(width:1fr,repeat([.],gap:1pt))#h(.4em)#page-format(l)
      ])))
    }
    outline(title:none,target:if k=="figures_list"{figure.where(kind:image)}else{figure.where(kind:table)})
    br()
  }
  pub-list("figures_list",[插图清单])
  pub-list("tables_list",[附表清单])
  for (k,l) in (("abbreviations",[缩写和符号清单]),("glossary",[术语表])){
    if has(m(k)){phase(l);m(k);br()}
  }
  mark(none,bpos)
  set heading(numbering:"1.1")
  show heading:it=>{
    let l=it.level
    let tb=[#mark(it.location(),opos)#prefix(it)#it.body]
    let f=if l <= 2{zh-sans}else{cn}
    if it.numbering==none{phase(tb)}else{
      block(width:100%,sticky:true,above:if l==1{22pt}else{10pt},below:if l==1{16pt}else{10pt},plain(tx(tb,z:if l==1{16pt}else if l==2{14pt}else{12pt},f:f,b:true)))
    }
  }
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  s("body")
  if has(s("bibliography")){br();heading(numbering:none,[参考文献]);plain(render-bib(s("bibliography"),size:12pt))}
  if has(s("appendix")){
    br()
    let ap=s("appendix")
    let nodes=if ap.func()==[].func(){ap.children}else{(ap,)}
    let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    let named=first!=none
    if named{
      counter(heading).update(0)
      let appnum(..v)={
        let a=v.pos()
        if a.len()==1{[附录 #numbering("A",a.first())]}
        else{[#numbering("A",a.first())#h(.2em)#a.slice(1).map(str).join(".")]}
      }
      set heading(numbering:appnum)
      show heading.where(level:1):it=>{
        br()
        phase([#mark(it.location(),opos)#prefix(it)#linebreak()#it.body])
      }
      let lead=nodes.slice(0,first)
      if lead.len()>0 and repr(lead.last().func())=="context"{lead.pop()}
      nodes.at(first)
      lead.join()
      nodes.slice(first+1).join()
    }else{
      heading(numbering:none,[附录 A])
      if has(m("appendix_title")){phase(m("appendix_title"),z:14pt)}
      ap
    }
  }
  if not blind and has(m("author_bio")){br();heading(numbering:none,[作者简历]);m("author_bio")}
}
