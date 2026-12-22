#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let degree=meta.at("degree",default:"academic")
  let level=if degree=="doctoral"{"博士"}else{"硕士"}
  let professional=degree=="professional"
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let s(k)=slots.at(k,default:[])
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let thesis=[武汉大学#level#text[学位论文]]
  let margins=(x:27mm,y:30mm)
  let hfont=zh-sans
  let mid(c,size,font:zh-serif,weight:"regular")=align(center,text(c,size:size,font:font,weight:weight))
  let block-page(c)=page(paper:"a4",margin:margins,header:none,footer:none,c)
  let pos(x)=[#metadata(x)<whu-phase>]
  let end-front()=query(<whu-front-stop>).first().location().page()
  let folio(fmt)=context if fmt!="I" or here().page()<=end-front(){
    align(center,text(font:latin-serif,size:10.5pt,counter(page).display(fmt)))
  }
  let header= context {
    let phase=query(<whu-phase>).filter(m=>m.location().page()<=here().page())
    if phase.len()>0{
      let start=phase.find(m=>m.value=="body")
      let local=if start!=none{here().page() - start.location().page() + 1}else{counter(page).get().first()}
      if start!=none or here().page()<=end-front(){align(center,text(size:10.5pt,if calc.odd(local){meta.title}else{thesis}))}
    }
  }
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true),justify:true)
  let statement(title,body,sign)=block-page({
    v(48pt);mid(title,18pt,font:hfont,weight:"bold");v(26pt)
    set text(size:14pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:14pt,spacing:14pt,first-line-indent:(amount:28pt,all:true))
    body;v(24pt);align(right,sign)
  })
  if not blind{
    block-page({
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
      grid(columns:(1fr,1fr),row-gutter:5pt,[分类号　#g("clc")],align(right,[密级　#g("security")]),[UDC　#g("udc")],align(right,[编号　10486]))
      v(70pt);mid(if professional{[硕士专业学位论文]}else{[#level　学　位　论　文]},24pt,font:hfont,weight:"bold")
      v(49pt);mid(meta.title,26pt,font:zh-kai,weight:"bold");v(1fr)
      let rows=(([研 究 生 姓 名：],author),([学　　　　 号：],p("student_id")),([指导教师姓名、职称：],p("supervisor"))) + (if professional{(([校外导师姓名、职称：],p("external_supervisor")),([专 业 类 别（领域）：],g("discipline")))}
         else{(([学 科、专 业 名 称：],g("discipline")),([研　究　方　向：],g("research")))})
      align(center,block(width:134mm,grid(columns:(56mm,1fr),row-gutter:12pt,align:(right+top,left+top),..rows.map(((k,x))=>(k,{set par(first-line-indent:0pt,justify:false);x})).flatten())))
      v(1fr);mid(g("date_zh"),14pt);v(12pt)
    })
    if g("title_en")!="" or s("abstract-en")!=[]{
      block-page({set par(first-line-indent:0pt,leading:8pt,spacing:8pt);v(88pt);mid(g("title_en"),22pt,font:latin-serif,weight:"bold")
        v(1fr);mid([By],14pt,font:latin-serif);v(13pt);mid(if p("author_en")!=""{p("author_en")}else{meta.authors.map(a=>a.at("name_en",default:a.name)).join(", ")},14pt,font:latin-serif)
        v(1fr);mid(g("date_en"),14pt,font:latin-serif);v(48pt)})
    }
    if p("signed_declaration")!=""{oni-embed-pdf-pages(p("signed_declaration"),pages:(1,))}
    else{statement([论文原创性声明],[本人郑重声明：所呈交的学位论文，是本人在导师指导下，独立进行研究工作所取得的研究成果，除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。],[学位论文作者（签名）：　　　　　　　　#parbreak()年　　　月　　　日])}
    if p("signed_authorization")!=""{oni-embed-pdf-pages(p("signed_authorization"),pages:(1,))}
    else{statement([武汉大学学位论文使用授权协议书],[
        本学位论文作者愿意遵守武汉大学关于保存、使用学位论文的管理办法及规定，即：学校有权保存学位论文的印刷本和电子版，并提供文献检索与阅览服务；学校可以采用影印、缩印、数字化或其它复制手段保存论文；在以教学与科研服务为目的前提下，学校可以在校园网内公布部分或全部内容。
        #parbreak()一、在本论文提交当年，同意在校园网内以及中国高等教育文献保障系统（CALIS）、高校学位论文系统提供查询及前十六页浏览服务。
        #parbreak()二、在本论文提交□当年/□一年/□两年/□三年以后，同意在校园网内允许读者在线浏览并下载全文，学校可以为存在馆际合作关系的兄弟高校用户提供文献传递服务和交换服务。（保密论文解密后遵守此规定）
      ],[论文作者（签名）：　　　　　　　　#parbreak()学号：　　　　　　　　#parbreak()学院：　　　　　　　　#parbreak()日期：　　　年　　月　　日])}
  }
  if level=="博士" and s("innovations")!=[]{block-page({mid([论文的主要创新点],18pt,font:hfont,weight:"bold");v(22pt);s("innovations")})}
  set page(paper:"a4",margin:margins,numbering:"I",header:header,footer:folio("I"),header-ascent:12pt,footer-descent:12pt)
  counter(page).update(1)
  let name-title(c)=heading(c,numbering:none)
  show heading: it=>context{
    let n=it.level
    let f=(hfont,zh-fangsong,hfont,zh-serif).at(calc.min(n,4)-1)
    let sz=(22pt,16pt,14pt,12pt).at(calc.min(n,4)-1)
    let above=(48pt,30pt,12pt,6pt).at(calc.min(n,4)-1)
    let below=(36pt,24pt,10pt,6pt).at(calc.min(n,4)-1)
    let z=counter(heading).at(it.location())
    let prefix=if it.numbering==none{[]}else{[#numbering(it.numbering,..z)#h(.65em)]}
    set par(first-line-indent:0pt,leading:calc.max(0pt,20pt-sz),spacing:calc.max(0pt,20pt-sz),justify:false)
    let body=text([#prefix#it.body],font:f,weight:"bold",size:if it.numbering==none{18pt}else{sz},top-edge:calc.min(sz,20pt),bottom-edge:0pt)
    block(width:100%,sticky:true,above:if it.numbering==none{12pt}else{above},below:if it.numbering==none{18pt}else{below},
      if n<=2{align(center,body)}else if n==4{[ #h(24pt)#body]}else{body})
  }
  heading([目　录],numbering:none,outlined:false)
  { show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt); outline(title:none,depth:3,indent:1em) }
  if s("abstract")!=[]{
    pagebreak(weak:true);pos(true);name-title([摘　要]);s("abstract")
    if meta.keywords_list.len()>0{v(8pt);text(font:hfont,weight:"bold")[关键词：#meta.keywords_list.join("；")]}
  }
  if s("abstract-en")!=[]{
    pagebreak(weak:true);pos(true);show heading:set text(font:latin-serif)
    name-title([ABSTRACT]);text(font:latin-serif,s("abstract-en"))
    if meta.keywords_en_list.len()>0{v(8pt);text(font:latin-serif,weight:"bold")[Key words: #meta.keywords_en_list.join("; ")]}
  }
  [#metadata(none)<whu-front-stop>]
  pagebreak(weak:true,to:if g("duplex")==true and not blind{"odd"}else{none})
  set page(numbering:"1",footer:folio("1"));counter(page).update(1);pos("body");counter(heading).update(0)
  set heading(numbering:"1.1")
  show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:21pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set math.equation(numbering:"(1)")
  let body-structure(c, appendix:false)={
    let items=if c.func()==[].func(){c.children}else{(c,)}
    let top(x)=x.func()==heading and x.depth==1
    let seen=false
    for x in items{
      if top(x){if seen{pagebreak(weak:true)};seen=true
        if appendix{heading([#x.body],numbering:(..ns)=>[附录 #numbering("A.1",..ns.pos())])}else{x}
      }else{x}
    }
  }
  body-structure(s("body"))
  if s("bibliography") not in (none, []){
    pagebreak(weak:true);heading([参考文献],numbering:none)
    let entries = slots.bib_entries
    let order = ("zh", "ja", "en", "ru", "ko")
    let grouped = order.map(lang => entries.filter(e => e.lang == lang)).flatten()
    let compiled = s("bibliography")
    let generated = oni-bib-default(mode:"hanging", entries:entries)
    let parts = if compiled.func() == [].func() { compiled.children } else { (compiled,) }
    let at = if entries.len() == 0 { none } else { parts.position(x => x == generated) }
    let bib = if at == none { compiled } else {
      // Preserve manually authored entries surrounding the engine-generated list.
      parts.slice(0, at).join()
      oni-bib-default(mode:"hanging", entries:grouped)
      parts.slice(at + 1).join()
    }
    render-bib(bib, size:10.5pt, leading:5.5pt, entry-spacing:5.5pt)
  }
  if s("appendix")!=[]{pagebreak(weak:true);counter(heading).update(0);body-structure(s("appendix"),appendix:true)}
  if not blind and s("publications")!=[]{pagebreak(weak:true);heading([攻读学位期间发表的科研成果],numbering:none);s("publications")}
  if not blind and s("acknowledgements")!=[]{pagebreak(weak:true);heading([致　谢],numbering:none);s("acknowledgements")}
}
