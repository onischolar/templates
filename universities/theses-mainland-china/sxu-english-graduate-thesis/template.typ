#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let has(k)=k in slots and slots.at(k)!=[]
  let blk=(paper:"a4",margin:(top:27.5mm,bottom:27.5mm,left:28mm,right:28mm))
  let br()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let word-gap=[#text("a") #text("b")].children.at(1).func()
  let raw(t)=if t.func()==word-gap{" "}else if t.func()==text{t.text}else if t.func()==[].func(){t.children.map(raw).join()}else if t.has("body"){raw(t.body)}else{""}
  let dual(t,en:false)={
    let s=raw(t)
    if s.contains("｜"){
      let xs=s.split("｜")
      if en{text(xs.first())}else{text(xs.slice(1).join("｜"))}
    }else{t}
  }
  let chno(..a)=if a.pos().len()==1{[Chapter #a.pos().first()#h(.55em)]}else{[#numbering("1.1",..a.pos())#h(.55em)]}
  let tx(c,n:12pt,f:face,w:"regular")=text([#c],font:f,size:n,weight:w)
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:6pt)
    tx(c,n:n,f:f,w:w)
  })
  let fields(xs,english:false)=align(center,block(width:95%,grid(
    columns:(if english{153pt}else{90pt},1fr),align:left+top,row-gutter:10pt,column-gutter:11pt,
    ..xs.map(((a,v))=>(tx(a,n:if english{16pt}else{14pt},f:if english{latin-serif}else{face}),
      tx(v,n:if english{16pt}else{14pt},f:if english{latin-serif}else{face}))).flatten())))
  let unpaginated(c)=page(..blk,header:none,footer:none,numbering:none,c)
  let dc=g("doctorate")==true
  let date=g("date")
  let cn-title=if g("title_zh")==""{meta.title}else{g("title_zh")}
  let school(art:false)=unpaginated({
    if art{v(29.25pt);align(left,image("cover-wordmark.png",width:211.9pt,alt:"Shanxi University"))}else{cen([山西大学],n:26pt,w:"bold")}
    v(10pt);cen([#if g("cohort")!=""{[#g("cohort")届]}#if dc{[博士]}else{[硕士]}学位论文],n:21pt)
    v(1fr);cen(cn-title,n:24pt,w:"bold");v(1fr)
    fields((([作者姓名],names.join("、")),([指导教师],p("supervisor")),([学科专业],g("discipline")),
      ([研究方向],g("field")),([培养单位],g("department")),([学习年限],g("duration"))))
    v(25mm);cen(date,n:14pt);v(6mm)
  })
  let en-cover()=unpaginated({
    let degree=if dc{"Doctoral"}else{"Master’s"}
    cen([Thesis for #degree degree, Shanxi University#if g("cohort")!=""{[, #g("cohort")]}],n:14pt,f:latin-serif)
    v(1fr);cen(meta.title,n:18pt,f:latin-serif,w:"bold");v(1fr)
    fields((([Student Name],if p("author_en")==""{names.join(", ")}else{p("author_en")}),([Supervisor],p("supervisor_en")),([Major],g("discipline_en")),
      ([Specialty],g("field_en")),([Department],g("department_en")),([Research Duration],g("duration_en"))),english:true)
    v(24mm);cen(g("date_en"),n:14pt,f:latin-serif);v(6mm)
  })
  let section(body,en-name,listed:true,english:false,n:16pt,source:none)={
    show heading:it=>block(width:100%,sticky:true,inset:(top:24pt),below:18pt,cen(body,n:n,f:if english{latin-serif}else{black},w:"bold"))
    rehead(source,[#body｜#en-name],outlined:listed)
  }
  let front-folio()=context cen(counter(page).display("I"),n:10.5pt,f:latin-serif)
  let rows(en:false)=context{
    set par(first-line-indent:0pt,leading:10pt,justify:false,spacing:0pt)
    for it in query(heading).filter(x=>x.outlined and x.level<=3){
      let loc=it.location()
      let mark=query(<sxu-main>).first()
      let fol=counter(page).at(loc).first()
      let code=if it.numbering!=none{
        let no=counter(heading).at(loc)
        if en{numbering(it.numbering,..no)}else{[#numbering("1.1",..no)#h(.55em)]}
      }else{[]}
      let s=if not en and it.numbering==none{raw(dual(it.body)).replace("　","")}else{dual(it.body,en:en)}
      let typ=if en{latin-serif}else if it.level==1{black}else{face}
      block(width:100%,breakable:false,above:0pt,below:10pt,[
        #h((it.level - 1) * 2em)#link(loc,tx([#code#s],f:typ,w:if en and it.level==1{"bold"}else{"regular"}))
        #h(.35em)#box(width:1fr,pdf.artifact(repeat[.]))#h(.35em)#tx(numbering(if loc.page() < mark.location().page(){"I"}else{"1"},fol),f:latin-serif)
      ])
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  school(art:true);en-cover();school()
  let content=nodes(slots.body)
  let toc=content.any(chapter) or has("abstract") or has("abstract-en")
  if toc{
    set page(..blk,numbering:none,header:none,footer:front-folio(),footer-descent:5.5mm - 10.5pt)
    counter(page).update(1)
    if has("abstract-en") or has("abstract"){
      {set text(font:latin-serif)
       section([Abstract],"Abstract",english:true,n:15pt)
       if has("abstract-en"){slots.at("abstract-en")}else{slots.abstract}
       let words=if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
       if words.len()>0{v(22pt);block({set par(first-line-indent:0pt);[#strong[Key words: ]#words.join("; ")]})}}
      br()
    }
    if has("abstract-en") and has("abstract"){
      section([摘　要],"摘要",n:15pt);slots.abstract
      if meta.keywords_list.len()>0{v(22pt);block({set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
      br()
    }
    section([Contents],"目录",listed:false,english:true);rows(en:true);br()
    section([目　录],"目录",listed:false);rows();br()
  }
  let hdr=context{
    let main=query(<sxu-main>).first().location().page()
    let x=query(heading).filter(t=>t.level==1 and t.location().page()<=here().page() and t.location().page()>=main).at(-1,default:none)
    let dt=if calc.even(here().page() - main + 1){meta.title}
      else if x==none{[]}
      else if x.numbering==none{
        let primary=raw(dual(x.body,en:true))
        if primary in ("Letter of commitment","Authorization statement"){dual(x.body)}else{dual(x.body,en:true)}
      }
      else{[#numbering(x.numbering,..counter(heading).at(x.location()))#dual(x.body,en:true)]}
    cen(dt,n:10.5pt)
  }
  set page(..blk,header:hdr,header-ascent:8.5mm,footer:context cen(counter(page).display("1"),n:10.5pt,f:latin-serif),footer-descent:5.5mm - 10.5pt,numbering:none)
  counter(page).update(1);[#metadata(none)<sxu-main>];counter(heading).update(0)
  set heading(numbering:chno)
  show heading:it=>{
    let k=it.level
    set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:0pt)
    let sz=if k==1{16pt}else if k==2{14pt}else{12pt}
    block(width:100%,sticky:true,inset:(top:if k<=2{24pt}else if k==3{12pt}else{6pt}),below:if k==1{18pt}else{6pt},
      align(if k==1{center}else{left},tx([#context numbering(it.numbering,..counter(heading).at(it.location()))#dual(it.body,en:true)],n:sz,f:latin-serif)))
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  let bucket(l)={
    let ap=query(<sxu-app>).filter(x=>x.location().page()<=l.page()).len()
    if ap>0{numbering("A",ap)}
    else{
      let ch=query(heading).filter(x=>x.level==1 and x.numbering!=none and x.location().page()<=l.page()).last(default:none)
      if ch==none{"1"}else{str(counter(heading).at(ch.location()).first())}
    }
  }
  let num(sel,n)=context{
    let qs=query(sel).filter(x=>x.numbering!=none).slice(0,n)
    let here-item=qs.at(-1,default:none)
    if here-item==none{[1-#n]}else{
      let ch=bucket(here-item.location())
      let j=qs.filter(x=>bucket(x.location())==ch).len()
      [#(ch)-#j]
    }
  }
  let ft-num(n)=num(fs,n)
  let tb-num(n)=num(ts,n)
  let eq-num(n)=[(#num(eq,n))]
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:11.5pt,spacing:0pt)
  show fs:set figure(supplement:[Fig.],numbering:ft-num)
  show ts:set figure(supplement:[Tab.],numbering:tb-num)
  show figure.where(kind:table):set figure.caption(position:top)
  let annotation(k)=block({
    set text(font:face,size:9pt)
    set par(first-line-indent:(amount:2em,all:true),justify:true,leading:13pt,spacing:0pt)
    k.body.body
  })
  show fs:f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotation(k)}else{cen(k.body,n:10.5pt,f:latin-serif)}
    show grid:q=>{show block.where(above:.35em):k=>block(above:4pt,k.body);q}
    set block(breakable:false)
    f
  }
  show ts:fl=>context {
    let pieces=nodes(fl.body)
    let tb=pieces.find(x=>x.func()==table)
    let hd=if tb==none{none}else{tb.children.at(0,default:none)}
    if tb==none or hd==none or hd.func()!=table.header or tb.children.any(x=>x.func()==table.hline){block(breakable:true,above:8pt,below:8pt,fl)}else{
      let n=tb.columns.len()
      let no=num(ts,counter(ts).at(fl.location()).first())
      let more=table.cell(colspan:n,inset:0pt,context if fl.caption!=none and here().page()>fl.location().page(){
        block(above:0pt,below:0pt,inset:(bottom:6pt),cen([Tab. #no#h(.65em)#fl.caption.body (continued)],n:10.5pt,f:latin-serif))
      })
      let translated=pieces.filter(x=>x.func()!=table)
      block(width:100%,breakable:true,above:8pt,below:8pt,{
        if fl.caption!=none{block(sticky:true,width:100%,below:5pt,fl.caption)}
        for x in translated{show block.where(above:.35em):q=>if q.body.func()==align{annotation(q)}else{cen(q.body,n:10.5pt,f:latin-serif)};x}
        table(columns:tb.columns,stroke:none,table.header(more,table.hline(stroke:1.2pt),..hd.children,table.hline(stroke:.5pt)),..tb.children.slice(1),table.hline(stroke:1.2pt))
      })
    }
  }
  set table(align:center+horizon,stroke:none,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show eq:set math.equation(supplement:[Eq.],numbering:eq-num,number-align:right)
  show eq:e=>if e.numbering==none{e}else{context layout(size=>{
    let item=math.equation(e.body,block:true,numbering:none,alt:e.at("alt",default:none))
    let tag=tx(numbering(e.numbering,..counter(math.equation).at(e.location())),f:latin-serif)
    let spare=(size.width - measure(item).width)/2
    if spare>measure(tag).width+12pt{
      grid(columns:(1fr,auto,1fr),align:horizon,[],item,
        box(width:100%)[#h(.65em)#box(width:1fr,pdf.artifact(repeat[.]))#h(.65em)#tag])
    }else{e}
  })}
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set footnote(numbering:i=>{
    let ns=query(footnote);let a=ns.at(i - 1,default:none)
    let j=if a==none{1}else{ns.slice(0,i).filter(q=>q.location().page()==a.location().page()).len()}
    if j<=20{str.from-unicode(0x245f+j)}else{str(j)}
  })
  let spread(xs,ap:false)={
    let ch=0
    if ap and not xs.any(chapter){[#metadata(none)<sxu-app>];section([Appendix],"附录",english:true)}
    let first=if ap{xs.position(chapter)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if chapter(x){
        if ch>0{br()}
        ch+=1

      }
      if chapter(x) and ap{
        [#metadata(none)<sxu-app>]
        let prefix=if idx==first{xs.slice(0,idx)}else{()}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        section([Appendix #numbering("A",ch) #dual(x.body,en:true)],[附录 #numbering("A",ch)　#dual(x.body)],english:true,source:x);prefix.join()
      }else{x}
    }
  }
  spread(content)
  if slots.bibliography!=none and slots.bibliography!=[]{
    br();section([Reference],"参考文献",english:true);render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:10pt)
  }
  if not b and has("publications"){br();section([Research achievements],"攻读学位期间取得的研究成果",english:true);slots.publications}
  if not b and has("acknowledgements"){br();section([Acknowledgment],"致谢",english:true);slots.acknowledgements}
  if has("appendix"){br();spread(nodes(slots.appendix),ap:true)}
  if not b{
    br();section([Personal profiles],"个人简况及联系方式",english:true)
    set par(first-line-indent:0pt)
    let who=if p("author_en")==""{names.join(", ")}else{p("author_en")}
    [Name: #who#linebreak()Gender: #p("profile_gender")#linebreak()Native place: #p("profile_native")#linebreak()
      Mobile contact: #p("phone")#linebreak()E-Mail: #p("email")#linebreak()Previous Education: #p("profile_education")]
    let form(t,e,body,sign)={
      br();show heading:it=>block(width:100%,sticky:true,inset:(top:24pt),below:18pt,cen(t,n:16pt,f:black,w:"bold"));heading([#e｜#t],numbering:none);{set par(first-line-indent:(amount:2em,all:true));body};v(44pt);align(left,{set par(first-line-indent:0pt);sign})
    }
    form([承　诺　书],"Letter of commitment",
      [本人郑重声明：所呈交的学位论文，是在导师指导下独立完成的，学位论文的知识产权属于山西大学。如果今后以其他单位名义发表与在读期间学位论文相关的内容，将承担法律责任。除文中已经注明引用的文献资料外，本学位论文不包括任何其他个人或集体已经发表或撰写过的成果。],
      [作者签名：#linebreak()20　年　月　日])
    form([学位论文使用授权声明],"Authorization statement",
      [本人完全了解山西大学有关保留、使用学位论文的规定，即：学校有权保留并向国家有关机关或机构送交论文的复印件和电子文档，允许论文被查阅和借阅，可以采用影印、缩印或扫描等手段保存、汇编学位论文。同意山西大学可以用不同方式在不同媒体上发表、传播论文的全部或部分内容。#parbreak()保密的学位论文在解密后遵守此协议。],
      [作者签名：#linebreak()导师签名：#linebreak()20　年　月　日])
  }
}
