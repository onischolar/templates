#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)=str(meta.at(k,default:""))
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let kind=g("degree")
  let doc=kind=="doctoral";let pro=kind=="professional"
  let degree=if doc{"博士"}else{"硕士"}
  let school="重庆邮电大学";let university="Chongqing University of Posts and Telecommunications"
  let degree-en=if doc{"DOCTORAL DISSERTATION"}else if pro{"MASTER THESIS FOR PROFESSIONAL DEGREE"}else{"MASTER THESIS"}
  let field=if pro{"专业学位类别"}else{"学科专业"}
  let face=latin-serif+zh-serif;let black=latin-serif.slice(0, -2)+zh-sans
  let sheet=(paper:"a4",margin:30mm)
  let duplex=meta.at("duplex",default:false)==true
  let new()=pagebreak(weak:true);let blank()=page(..sheet,header:none,footer:none,numbering:none,[])
  let leaf(c)={page(..sheet,header:none,footer:none,numbering:none,c);if duplex{blank()}}
  let centerline(c,size:16pt,font:face,weight:"regular")=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:calc.max(2pt,20pt - size),justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let underline-field(c)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),align(center,c))
  let fields(pairs,columns:(39mm,1fr),row-gutter:5pt)=grid(columns:columns,align:left+horizon,row-gutter:row-gutter,
    ..pairs.map(((k,value))=>(k,underline-field(value))).flatten())
  let children(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.has("text"){str(c.text)}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:7pt,justify:false)
    v(0mm)
    centerline(text(school,tracking:12pt),size:22pt)
    v(6pt);centerline(upper(university),size:12pt)
    v(20mm)
    centerline(if pro{[专业学位硕士学位论文]}else{[#degree#h(0pt)学位论文]},size:42pt)
    v(14pt);centerline(degree-en,size:16pt)
    v(20mm);align(center,image("assets/emblem.jpg",width:51mm,height:51mm,fit:"contain"))
    v(6mm)
    set text(weight:"bold")
    context {
      set text(size:18pt)
      let parts=();let row=""
      for ch in meta.title.clusters(){if row!="" and measure(text(row+ch)).width>110mm{parts.push(row);row=""};row+=ch}
      if row!=""{parts.push(row)}
      fields(parts.enumerate().map(((i,vv)) => (if i==0{"论文题目"}else{""},vv)),columns:(38mm,1fr))
    }
    v(1fr)
    align(center,block(width:113mm,text(size:16pt,fields(((field,g("major")),("学　　号",private("student_id")),
      ("作者姓名",names.join("、")),("指导教师",private("advisor")),("学　　院",g("school"))),row-gutter:7pt))))
    v(3mm)
  })
  leaf({
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    grid(columns:(19mm,1fr,10mm,14mm,1fr),row-gutter:12pt,align:left+horizon,
      [学校代码],underline-field([10617]),[],[UDC],underline-field(g("udc")),
      [分 类 号],underline-field(g("clc")),[],[密级],underline-field(g("secrecy")))
    v(24mm);centerline([学　 位　 论　 文],size:36pt,weight:"bold")
    v(12mm);centerline(underline-field(meta.title),size:18pt,weight:"bold")
    v(8mm);align(center,block(width:72mm,underline-field(text(names.join("、"),size:16pt,weight:"bold"))))
    v(24mm);text(size:14pt,fields((("指导教师",private("advisor")),("",private("advisor_two")))))
    v(15mm)
    grid(columns:(29mm,1fr,9mm,31mm,1fr),row-gutter:14pt,align:left+horizon,
      [申请学位级别],underline-field(degree),[],[#field],underline-field(g("major")))
    v(9mm);fields((("专业学位领域",g("field")),))
    v(2mm)
    grid(columns:(36mm,1fr,4mm,28mm,1fr),align:left+horizon,
      [答辩委员会主席],underline-field(private("chair")),[],[论文答辩日期],underline-field(g("defense_date")))
    v(10mm);fields((("学位授予单位和日期",school+"　"+g("award_date")),))
  })
  leaf({
    set text(lang:"en",font:face)
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    v(5mm);centerline(g("title_en"),size:18pt,weight:"bold")
    v(60mm)
    centerline(if doc{[A Doctoral Dissertation Submitted to]}else if pro{[A Thesis for the Professional Master’s Degree Submitted to]}else{[A Master’s Thesis Submitted to]},size:15pt,weight:"bold")
    v(7pt);centerline(university,size:15pt,weight:"bold")
    v(1fr)
    align(center,block(width:115mm,text(size:14pt,fields(((if pro{"Professional Degree"}else{"Discipline"},g("major_en")),
      ("Student ID",private("student_id")),("Author",private("candidate_en")),("Supervisor",private("advisor_en")),("School",g("school_en"))),row-gutter:9pt))))
    v(20mm)
  })
  if not blind{
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))
      if duplex{blank()}
    }else{leaf({
      v(3mm);centerline(school,size:16pt,weight:"bold");v(8pt);centerline([学位论文独创性声明],size:16pt,weight:"bold");v(14pt)
      par([本人郑重声明：所呈交的学位论文，是本人在导师指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文中不包含其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在论文中以明确方式标明。本人完全知晓本声明的法律后果由本人承担。])
      v(19pt);align(right,[学位论文作者签名：　　　　　　　　　　 #linebreak()日期：　　年　　月　　日])
      v(19mm);centerline(school,size:16pt,weight:"bold");v(8pt);centerline([学位论文使用授权书],size:16pt,weight:"bold");v(14pt)
      par([本人同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。])
      par([本学位论文属于：#linebreak()□ 公开论文#linebreak()□ 涉密论文，保密　　年，过保密期后适用本授权书。])
      centerline([（请在以上方框内选择打“√”）],size:12pt)
      v(21pt);centerline([作者签名：　　　　　　　导师签名：　　　　　　　],size:12pt)
      v(9pt);align(right,[日期：　　年　　月　　日])
    })}
  }
  let sections=label("cqupt-front")
  let boundary=label("cqupt-end")
  let start(t)=[#metadata(t)#sections]
  let wrap(t,c)={
    start(t);c
    [#metadata(none)#boundary]
    if duplex{pagebreak(weak:true,to:"odd")}else{new()}
  }
  let logical(p)={
    let ss=query(sections)
    let es=query(boundary)
    let total=0
    for (i,s) in ss.enumerate(){
      let a=s.location().page()
      let b=es.at(i,default:s).location().page()
      if p>=a and p <= b{return (total + p - a + 1,s.value)}
      total+=b - a + 1
    }
    (0,[])
  }
  let chapnum(..ns)={
    let pos=ns.pos()
    if pos.len()==1{[第 #pos.first() 章]}else{numbering("1.1",..pos)}
  }
  set heading(numbering:chapnum)
  show heading:it=>context{
    let depth=it.level
    let s=(if it.numbering==none{16pt}else{15pt},14pt,14pt,12pt).at(depth - 1,default:12pt)
    let htext=if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.66em)#it.body]}
    let prev=query(heading).filter(h=>h.location().page()==it.location().page() and h.location().position().y < it.location().position().y).last(default:none)
    let adjacent=prev!=none and it.location().position().y - prev.location().position().y <= 23pt
    set par(first-line-indent:0pt,leading:20pt - s,justify:false)
    let top = if depth==1{v(21pt)}else{[]}
    top
    align(if depth==1{center}else{left},block(sticky:true,above:if depth==1 or adjacent{0pt}else{if depth==2{15pt}else{10pt}},
      below:if depth==1{18pt}else{6pt},text(htext,font:black,size:s)))
  }
  let running(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),align(center,text(c,font:face,size:10.5pt)))
  set page(..sheet,header-ascent:22%,header:context{let (n,title)=logical(here().page());if n>0{running(title)}},
    footer:context{let (n,_)=logical(here().page());if n>0{align(center,text(numbering("I",n),size:9pt))}});set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let (b,symbols)=((),())
  let abbr=()
  let take=0
  for it in children(slots.body){
    if it.func()==heading and it.depth==1{
      take=if plain(it.body)=="主要符号表"{1}else if plain(it.body)=="缩略词表"{2}else{0}
      if take==0{b.push(it)}
    }else if take==1{symbols.push(it)}else if take==2{abbr.push(it)}else{b.push(it)}
  }
  let summary(title,c,keywords,english:false)={
    set text(lang:if english{"en"}else{"zh"})
    heading(title,numbering:none);c
    if keywords.len()>0{v(20pt);par(first-line-indent:0pt,[#text(if english{[Keywords: ]}else{[关键词：]},weight:"bold")#keywords.join(if english{", "}else{"，"})])}
  }
  if "abstract" in slots{wrap([摘 要],summary([摘　要],slots.abstract,meta.keywords_list))}
  if "abstract-en" in slots{wrap([ABSTRACT],summary([ABSTRACT],slots.at("abstract-en"),meta.keywords_en_list,english:true))}
  let main=label("cqupt-main")
  let folio(loc)={
    let n=loc.page()
    let m=query(main).first().location().page()
    if n>=m{str(n - m + 1)}else{numbering("I",logical(n).first())}
  }
  let toc-row(pref,t,loc,depth:1)=link(loc,block(par(first-line-indent:0pt,leading:5pt,[
    #set text(size:12pt,font:if depth==1{black}else{face})
    #h((depth - 1)*1.8em)#pref#t#h(.3em)#box(width:1fr,repeat[·])#h(.3em)#folio(loc)
  ])))
  show outline.entry:it=>context toc-row(it.prefix(),it.body(),it.element.location(),depth:it.level)
  wrap([目 录],{
    heading([目　录],numbering:none,outlined:false)
    outline(title:none,depth:3)
  })
  let app=counter("cqupt-app")
  let figure-n(n,loc)={
    let a=app.at(loc).first()
    let c=counter(heading).at(loc).at(0,default:1)
    if a>0{numbering("A-1",a,n)}else{numbering("1-1",c,n)}
  }
  let cap-parts(c)={
    let bits=children(c)
    let split=bits.position(i=>i.func()==linebreak)
    if split==none{(c,[])}else{(bits.slice(0,split).join(),bits.slice(split + 1).join())}
  }
  context for (key,title,prefix) in ((figure.where(kind:image),[图目录],[图]),(figure.where(kind:table),[表目录],[表])){
    let fs=query(key).filter(f=>f.has("caption") and f.caption!=none)
    if fs.len()>0{wrap(title,{
      heading(title,numbering:none)
      for f in fs{
        let loc=f.location();let n=figure-n(counter(key).at(loc).first(),loc)
        toc-row([#prefix #n #h(.5em)],cap-parts(f.caption.body).first(),loc)
      }
    })}
  }
  for (title,content) in (([主要符号表],symbols),([缩略词表],abbr)){
    if content.len()>0{wrap(title,{heading(title,numbering:none);content.join()})}
  }
  let head()=context{
    let base=query(main).first().location().page()
    let p=here().page()
    let hs=query(heading.where(level:1)).filter(h=>h.location().page()>=base and h.location().page() <= p)
    let it=hs.last(default:none)
    let title=if calc.even(p - base + 1){[#school#degree#h(0pt)学位论文]}else if it==none{[]}else if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.55em)#it.body]}
    running(title)
  }
  set page(..sheet,header-ascent:22%,header:head(),footer:context align(center,text(folio(here()),size:9pt)))
  [#metadata(none)#main]
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10.5pt)
  let local-n(n)=figure-n(n,here())
  show figure.where(kind:image):set figure(numbering:local-n,supplement:[图])
  show figure.where(kind:table):set figure(numbering:local-n,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context{
    let (zh,en)=cap-parts(it.body)
    let n=counter(figure.where(kind:it.kind)).at(here()).first()
    let nr=figure-n(n,here())
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    align(center,text(size:10.5pt,[#it.supplement #nr #h(.5em)#zh#if en!=[]{linebreak();[ #if it.kind==table{[Table]}else{[Fig.]} #nr #h(.5em)#en]}]))
  }
  let en-caption(f,c)=context{
    let loc=f.location()
    let n=figure-n(counter(figure.where(kind:f.kind)).at(loc).first(),loc)
    let prefix=if f.kind==table{[Table]}else{[Fig.]}
    align(center,block(above:3pt,below:3pt,text([#prefix #n #h(.5em)#c],size:10.5pt)))
  }
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):it=>if it.body.func()==align or plain(it.body).match(regex("^\\([a-z]\\)"))!=none{it}else{en-caption(f,it.body)}
    f
  }
  show figure.where(kind:table):f=>{
    let rest=children(f.body).filter(x=>x.func()!=table)
    show block.where(above:.35em):it=>if it.body.func()==align{it}else{[]}
    show table:it=>{
      {
        show block.where(above:.35em):b=>if b.body.func()==align{[]}else{en-caption(f,b.body)}
        rest.join()
      }
      it
    }
    f
  }
  show figure:set align(center)
  show figure:set block(spacing:8pt)
  show figure.where(kind:"algorithm"): f=>{show line:set block(above:4pt,below:4pt);f}
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,first-line-indent:0pt,justify:false)
  show math.equation.where(block:true):set math.equation(numbering:n=>[(#local-n(n))],number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let first=true
  for it in b{
    if it.func()==heading and it.depth==1{
      if not first{new()}
      reset();first=false
    }
    it
  }
  let finish(t,c)={new();heading(t,numbering:none);c}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){finish([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt))}
  if "appendix" in slots{
    let ix=0;let appendix=children(slots.appendix);let first=appendix.position(it=>it.func()==heading and it.at("depth",default:1)==1)
    if first!=none and first>0{
      let intro=appendix.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      appendix=(appendix.at(first),)+intro+appendix.slice(first+1)
    }
    if first==none{
      new();ix=1;app.update(ix);reset();counter(heading).update((ix,))
      heading([附录 A],numbering:none)
    }
    for it in appendix{
      if it.func()==heading and it.depth==1{
        ix+=1;new();app.update(ix);reset();counter(heading).update((ix,))
        preserve-heading(it,heading([附录 #numbering("A",ix)　#it.body],numbering:none))
      }else if it.func()==heading{
        preserve-heading(it,heading(it.body,level:it.depth,numbering:(..ns)=>numbering("A.1",..ns.pos())))
      }else{it}
    }
  }
  if not blind and "publications" in slots{
    new();heading([作者简介],numbering:none)
    let parts=children(slots.publications)
    let depths=parts.filter(x=>x.func()==heading).map(x=>x.depth);let min-depth=if depths.len()>0{calc.min(..depths)}else{1}
    let track=()
    for it in parts{
      if it.func()==heading{
        let d=it.depth - min-depth + 1
        while track.len() < d{track.push(0)}
        track=track.slice(0,d);track.at(d - 1)=track.at(d - 1) + 1
        let marker=numbering(if d==1{"1."}else{"1.1"},..track)
        preserve-heading(it,heading([#marker #it.body],level:d + 1,numbering:none))
      }else{it}
    }
  }
  if not blind and "acknowledgements" in slots{finish([致　谢],slots.acknowledgements)}
}
