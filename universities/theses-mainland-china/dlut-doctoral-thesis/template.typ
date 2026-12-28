#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let author=names.join("、")
  let private(k)=if blind{""}else{g(k)}
  let english=g("language",d:"zh")=="en"
  let human=false
  let design=false
  let step=6pt
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let plain(c)=block(width:100%,above:0pt,below:0pt,c)
  let next()=pagebreak(weak:true)
  let odd-next()={
    if g("print_duplex",d:false){
      [#metadata(none)<duplex-end>]
      pagebreak(to:"odd",weak:true)
      [#metadata(none)<duplex-start>]
    }else{next()}
  }
  let is-blank-page()={
    let p=here().page()
    query(<duplex-end>).zip(query(<duplex-start>)).any(pair=>pair.first().location().page() < p and p < pair.last().location().page())
  }
  let fixed-title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  let cover-row(label,value)=(
    align(right,text(font:zh-serif,label)),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center,value))
  )
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:35mm,bottom:25mm),numbering:none,header:none,footer:none)
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,top-edge:1em,bottom-edge:0pt,fill:black,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"CN"})
  set par(first-line-indent:(amount:2em,all:true),leading:step,spacing:step,justify:true)
  set footnote(numbering:"1")
  show heading: set text(font:if english{latin-serif}else{zh-sans},weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:step,spacing:step)
  show heading: set block(above:step+4pt,below:step,sticky:true)
  show heading.where(level:1): set text(size:15pt)
  show heading.where(level:1): set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:3): set text(size:12pt)
  show heading.where(level:4): set text(size:12pt)
  show heading.where(level:1,numbering:none): set align(center)
  show figure.caption: set text(size:10.5pt,font:if english{latin-serif}else{zh-serif})
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure.caption(separator:h(.5em))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show link:set text(fill:black)
  let cover()={
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
    set text(font:zh-serif,size:15pt,lang:"zh")
    v(4mm)
    if english {
      set text(font:latin-serif,lang:"en",size:14pt)
      centerline(text(size:20pt,weight:"bold",meta.title))
      if has(g("title_zh")){v(6pt);centerline(text(font:zh-serif,size:16pt,g("title_zh")))}
      v(24pt)
      centerline([by])
      centerline(author)
      if has(private("student_id")){centerline(private("student_id"))}
      v(18pt)
      centerline([to])
      if has(g("college")){centerline(g("college"))}
      centerline([in partial fulfillment of the requirements])
      centerline([for the degree of])
      centerline(strong[Doctor of Philosophy])
      centerline([in the subject of])
      if has(g("major")){centerline(g("major"))}
      v(18pt)
      if has(g("date")){centerline([on]);centerline(g("date"))}
      if has(private("supervisor")){v(18pt);centerline([Dissertation Supervisors]);centerline(private("supervisor"))}
      v(1fr)
      centerline(text(font:zh-sans,size:22pt)[大连理工大学])
      centerline(text(size:14pt)[Dalian University of Technology])
    } else {
    centerline(text(font:zh-sans,size:24pt,weight:"regular")[博士学位论文])
    v(25mm)
    centerline(text(font:zh-sans,size:22pt,weight:"bold",meta.title))
    if has(meta.at("title_en",default:"")){v(8pt);centerline(text(font:latin-serif,size:16pt,weight:"bold",g("title_en")))}
    v(1fr)
    align(center,block(width:110mm,grid(columns:(39mm,1fr),column-gutter:6pt,row-gutter:14pt,align:(right,left),
      ..cover-row([作者姓名：],author),
      ..cover-row([学　号：],private("student_id")),
      ..cover-row([指导教师：],private("supervisor")),
      ..cover-row([学科、专业：],g("major")),
      ..cover-row([答辩日期：],g("date"))
    )))
    v(1fr)
    centerline(text(font:zh-sans,size:22pt)[大连理工大学])
    centerline(text(font:latin-serif,size:14pt)[Dalian University of Technology])
    v(39mm)
    }
  }
  cover()
  next()
  if not blind and g("statement",d:true){
    if english{
      set text(font:latin-serif,lang:"en")
      centerline(text(size:18pt,weight:"bold")[Dalian University of Technology Dissertation])
      centerline(text(size:18pt,weight:"bold")[Originality Declaration])
      v(18pt)
      [I declare that this dissertation is the result of independent research conducted under my supervisor's guidance. All sources used and contributions made by others are acknowledged. I understand that I bear responsibility for the accuracy of this declaration.]
      v(25pt)
      plain([Dissertation Title: #meta.title])
      v(35pt)
      align(right)[Author Signature: #h(25mm) Date: #h(20mm)]
      next()
    }
    set text(font:zh-serif,lang:"zh")
    set par(first-line-indent:(amount:2em,all:true),justify:true,leading:step,spacing:step)
    centerline(text(font:zh-sans,size:18pt,weight:"bold")[学位论文原创性声明])
    v(12pt)
    [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经指明引用的内容外，学位论文不含任何其他个人、法人或者非法人组织已经发表或尚未发表的作品，且学位论文中已经指明作者姓名或者名称、作品名称的内容，不影响该作品的正常使用，也不存在不合理地损害相关权利人的合法权益的任何情形。对学位论文研究做出重要贡献的个人和法人或者非法人组织，均已在论文中以明确方式标明，且不存在任何著作权纠纷。若因声明不实，本人愿意为此承当相应的法律责任。]
    v(12pt)
    plain([学位论文题目：#if english{g("title_zh")}else{meta.title}])
    v(24pt)
    align(right)[作者签名：#h(28mm) 日期：#h(20mm)]
    if not english{
    v(30pt)
    centerline(text(font:zh-sans,size:18pt,weight:"bold")[大连理工大学学位论文版权使用授权书])
    v(12pt)
    [本人完全了解大连理工大学有关学位论文知识产权的规定，在校攻读学位期间论文工作的知识产权属于大连理工大学，允许论文被查阅和借阅。学校有权保留论文并向国家有关部门或机构送交论文的复印件和电子版，可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编学位论文。]
    v(12pt)
    plain([学位论文题目：#meta.title])
    v(24pt)
    align(right)[作者签名：#h(28mm) 日期：#h(20mm)]
    v(26pt)
    align(right)[导师签名：#h(28mm) 日期：#h(20mm)]
    }
    odd-next()
  }
  let head= context if not is-blank-page(){block(width:100%,above:0pt,below:0pt,{
    centerline(text(font:zh-serif,size:10.5pt,if calc.odd(counter(page).get().first()){if english{[Dalian University of Technology Doctoral Dissertation]}else{[大连理工大学博士学位论文]}}else{meta.title}))
    v(3pt)
    line(length:100%,stroke:.5pt)
  })}
  let front-format=if english{"-I-"}else{"I"}
  set page(numbering:front-format,number-align:bottom+center,header:head,header-ascent:7mm,footer:context if not is-blank-page(){align(center,numbering(front-format,counter(page).get().first()))},footer-descent:6mm)
  counter(page).update(1)
  let abs(en:false)={
    
    fixed-title(if en{[ABSTRACT]}else{[摘 要]})
    if en{set text(font:latin-serif,lang:"en");s("abstract-en")}else{set text(font:zh-serif,lang:"zh");s("abstract")}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(step);block({set par(first-line-indent:0pt);strong(if en{[Key Words: ]}else{[关键词：]});kw.join(if en{"; "}else{"；"})})}
  }
  if english {
    if has(s("abstract-en")){abs(en:true);odd-next()}
    if has(s("abstract")){abs();odd-next()}
  }else{
    if has(s("abstract")){abs();odd-next()}
    if has(s("abstract-en")){abs(en:true);odd-next()}
  }
  let list-outline(title,target)={
    fixed-title(title,listed:false)
    outline(title:none,target:target)
    next()
  }
  if has(s("body")) or has(s("appendix")){
  fixed-title(if english{[TABLE OF CONTENTS]}else{[目 录]},listed:false)
  {
    show outline.entry:set text(size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:step,spacing:step,justify:false)
    show outline.entry: oni-app-outline
    outline(title:none,depth:3,indent:2em)
  }
  next()
  if not english {
    fixed-title([TABLE OF CONTENTS],listed:false)
    {
      set text(font:latin-serif,lang:"en")
      let translations=g("headings_en").split("\n")
      show outline.entry: e=>link(e.element.location(),context{
        let hd=e.element
        let all=query(heading).filter(y=>y.numbering!=none and y.outlined and y.level<=3)
        let k=all.position(y=>y.location()==hd.location())
        let aliases=(([摘 要],[Abstract in Chinese]),([ABSTRACT],[Abstract in English]),([主要符号表],[List of Symbols]),([参考文献],[References]),([结论],[Conclusion]),([致谢],[Acknowledgements]),([作者简介],[Author Biography]),([攻读博士学位期间科研项目及科研成果],[Research Projects and Publications]))
        let pair=aliases.find(x=>x.first()==hd.body)
        let tr=if k==none{""}else{translations.at(k,default:"")}
        let title=if tr!=""{tr}else if pair!=none{pair.last()}else{oni-app-visible(hd.body)}
        e.indented(e.prefix(),[#title#h(.25em)#box(width:1fr,repeat[.])#h(.25em)#e.page()])
      })
      outline(title:none,depth:3,indent:2em)
    }
    next()
  }
  }
  context {
    if query(figure.where(kind:image)).len()>0{
      list-outline(if english{[List of Figures]}else{[图目录]},figure.where(kind:image))
    }
    if query(figure.where(kind:table)).len()>0{
      list-outline(if english{[List of Tables]}else{[表目录]},figure.where(kind:table))
    }
  }
  if has(s("symbols")){fixed-title(if english{[List of Symbols]}else{[主要符号表]});s("symbols");next()}
  set page(numbering:if english{"-1-"}else{"1"},footer:auto)
  counter(page).update(1)
  counter(heading).update(0)
  let chapter-number(..a)=numbering("1.1",..a.pos())
  let app-number(..a)={
    let n=a.pos()
    if n.len()==1{if english{[Appendix #numbering("A",n.first())]}else{[附录 #numbering("A",n.first())]}}
    else{numbering("A.1",..n)}
  }
  let section-content(c,app:false)={
    set heading(numbering:if app{app-number}else{chapter-number})
    let n(p)=if app{[#numbering("A",counter(heading).get().first())#"."#p]}else{[#counter(heading).get().first()#"."#p]}
    set math.equation(numbering:p=>[(#n(p))])
    show figure.where(kind:image):set figure(numbering:n,supplement:if english{[Figure]}else{[图]})
    show figure.where(kind:table):set figure(numbering:n,supplement:if english{[Table]}else{[表]})
    show heading.where(level:1): it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set align(if false{center}else{left})
      if app and oni-is-bare-app(it.body) { oni-app-label(it, gap: 6pt) } else { it }
    }
    c
  }
  section-content(s("body"))
  let end(k,t,showit:true)={if showit and has(s(k)){next();fixed-title(t);s(k)}}
  end("conclusion",if english{[Conclusion]}else{[结论]})
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    fixed-title(if english{[References]}else{[参考文献]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:step,entry-spacing:step,hanging-indent:2em)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if children.any(x=>x.func()==heading and x.depth==1){section-content(a,app:true)}
    else{section-content([#heading(level:1,if english {oni-bare-app-en} else {oni-bare-app-cn}) #a],app:true)}
  }
  end("publications",if english{[Research Projects and Publications]}else{[攻读博士学位期间科研项目及科研成果]},showit:not blind)
  end("acknowledgements",if english{[Acknowledgements]}else{[致谢]},showit:not blind)
  end("biography",if english{[Author Biography]}else{[作者简介]},showit:not blind)
  if english and not blind and g("statement",d:true){
    next()
    set text(font:zh-serif,lang:"zh")
    fixed-title([大连理工大学学位论文版权使用授权书],listed:false)
    [本人完全了解大连理工大学有关学位论文知识产权的规定，在校攻读学位期间论文工作的知识产权属于大连理工大学，允许论文被查阅和借阅。学校有权保留论文并向国家有关部门或机构送交论文的复印件和电子版，可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编学位论文。]
    v(12pt)
    plain([学位论文题目：#g("title_zh")])
    v(25pt)
    align(right)[作者签名：#h(28mm) 日期：#h(20mm)]
    v(25pt)
    align(right)[导师签名：#h(28mm) 日期：#h(20mm)]
  }
}
