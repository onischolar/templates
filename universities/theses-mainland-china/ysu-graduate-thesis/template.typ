#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral",d:false)==true
  let professional=g("professional",d:false)==true
  let level=if phd{"博士"}else{"硕士"}
  let kind=if professional{"专业"}else{"学术"}
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let geo=(paper:"a4",margin:(x:28mm,y:30mm))
  let next()=pagebreak(weak:true)
  let odd()={
    [#metadata(none)<ysu-before>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<ysu-after>]
  }
  let blank-pg(i)=calc.even(i) and query(<ysu-before>).zip(query(<ysu-after>)).any(((a,b))=>
    a.location().page() < i and i < b.location().page())
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let center-text(c,n:14pt,f:face,w:"regular")=block(width:100%,{
    set par(first-line-indent:0pt,leading:calc.max(0pt,22pt - n),spacing:calc.max(0pt,22pt - n),justify:false)
    align(center,text(font:f,size:n,weight:w,c))
  })
  let row(k,v,n:14pt,key:hei,val:face)=(text(font:key,size:n,k),text(font:val,size:n,v))
  let form(rows,w:128mm,label:36mm)=align(center,block(width:w,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(label,1fr),column-gutter:3mm,row-gutter:7pt,align:left+horizon,..rows)
  }))
  let bare(c)=page(..geo,header:none,footer:none,numbering:none,c)
  let back=page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,[])
  let zh-title=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()#h(2em)——#g("subtitle")]}
  let en-title=if g("subtitle_en")==""{g("title_en")}else{[#g("title_en"): #g("subtitle_en")]}
  let supervisor=(p("advisor"),p("advisor_rank")).filter(x=>x!="").join(" ")
  let assistant=(p("coadvisor"),p("coadvisor_rank")).filter(x=>x!="").join(" ")
  let degree=if g("degree_cn")==""{level}else{g("degree_cn")}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  let badge=(if phd{"doctoral"}else{"masters"})+"-"+(if professional{"professional"}else{"academic"})+".png"
  if not blind and p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
  else{
    page(paper:"a4",margin:(x:0pt,y:15mm),fill:if phd{rgb(231,216,173)}else{rgb(185,203,227)},
      header:none,footer:none,numbering:none,{
      v(17mm);align(center,image(badge,width:116mm));v(15mm)
      form(row([论 文 题 名],zh-title,n:18pt,key:kai,val:kai),w:145mm,label:39mm)
      v(1fr)
      form((..row([作 者 姓 名],names.join("、"),n:18pt,key:kai,val:kai),
        ..row([学 科 专 业],g("major"),n:18pt,key:kai,val:kai),
        ..row([指 导 教 师],supervisor,n:18pt,key:kai,val:kai)),w:145mm,label:39mm)
      v(.55fr);center-text(p("submitted"),n:18pt,f:latin-serif);v(12mm)
    })
  }
  back
  bare({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    grid(columns:(1fr,auto),row-gutter:4pt,[中图分类号：#g("classification")],[学校代码：10216],
      [UDC：#g("udc")],[密级：#if g("security")==""{[公开]}else{g("security")}])
    v(24mm);center-text([#kind#[]学位#level#[]学位论文],n:18pt,w:"bold")
    if professional and g("type_cn")!=""{center-text([（#g("type_cn")）],n:16pt)}
    if g("equivalent",d:false)==true{center-text([（同等学力人员）],n:16pt)}
    v(9mm);center-text(zh-title,n:22pt,f:hei,w:"bold");v(1fr)
    form((..row([#level 研究生：],names.join("、")),..row([导　　　师：],supervisor),
      ..if assistant not in (none, ""){row([副　导　师：],assistant)}else{()},..row([申 请 学 位：],g("degree_cn")),
      ..row([学 科 专 业：],g("major")),..row([所 属 学 院：],p("college")),
      ..row([答 辩 日 期：],p("defense_date")),..row([授予学位单位：],[燕山大学])))
    v(15mm)
  })
  back
  if g("title_en")!=""{
    bare({
      let el(c,n:15pt,w:"regular")=center-text(c,n:n,f:latin-serif,w:w)
      v(12mm);el(en-title,n:18pt,w:"bold");v(20mm)
      el([A dissertation submitted to]);el([Yanshan University])
      el([in partial fulfillment of the requirement for the degree of])
      el([#(if phd{"Doctor"}else{"Master"}) of #g("degree_en")]);el([in #g("major_en")])
      if not blind{
        v(10mm);el([By]);el(if p("author_en")!=""{p("author_en")}else{names.join(", ")})
        v(11mm);el([Supervisor: #p("advisor_en")])
        if p("coadvisor_en")!=""{el([Assistant Supervisor: #p("coadvisor_en")])}
      }
      v(1fr)
      if p("college_en")!=""{el([School of #p("college_en"), Yanshan University],w:"bold")}
      if p("submitted_en")!=""{el(p("submitted_en"),w:"bold")}
      v(10mm)
    })
    back
  }
  let top-line(t)=block(width:100%,height:24pt,spacing:0pt,{
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    place(top+center,text(font:face,size:10.5pt,t))
    place(bottom+left,dy:-3pt,line(length:100%,stroke:1.5pt))
    place(bottom+left,line(length:100%,stroke:.45pt))
  })
  if not blind and p("declaration_pdf")!=""{
    oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,));back
  }else if not blind and "declaration" in slots{
    page(..geo,header:top-line([燕山大学#degree#[]学位论文]),header-ascent:0pt,footer:none,numbering:none,slots.declaration)
    back
  }
  let marker(t)=place(top+left,{show heading: hide; heading(t,numbering:none)})
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..v)=>{
    let i=v.pos()
    if i.len()==1{[第 #i.first() 章]}else{numbering("1.1",..i)}
  })
  show heading:hd=>{
    let index=calc.min(hd.level - 1,3)
    let fs=(18pt,15pt,14pt,12pt).at(index)
    let sp=(22pt,11pt,11pt,0pt).at(index)
    let c=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(1em)#hd.body]}
    set text(font:hei,size:fs,top-edge:1em,bottom-edge:0pt)
    set par(leading:22pt - fs,spacing:22pt - fs,first-line-indent:0pt,justify:false)
    block(width:100%,sticky:true,above:sp,below:sp,align(if index==0{center}else{left},c))
  }
  let fol(k)=context if not blank-pg(here().page()){
    align(center,text(font:latin-serif,size:10.5pt,counter(page).display(k)))
  }
  let footer-descent=1.2mm
  let running=context{
    counter(footnote).update(0)
    let i=here().page()
    if not blank-pg(i){
      let hd=query(heading.where(level:1)).filter(x=>x.location().page()<=i).last(default:none)
      let toc=query(<ysu-toc>).filter(x=>x.location().page()<=i).last(default:none)
      let caption=if calc.odd(i) and toc!=none and (hd==none or toc.location().page()>hd.location().page()){[目次]}
      else if calc.even(i) or hd==none{[燕山大学#degree#[]学位论文]}
      else if hd.numbering==none{hd.body}
      else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)#hd.body]}
      top-line(caption)
    }
  }
  set page(..geo,header:running,header-ascent:0pt,footer:fol("I"),footer-descent:footer-descent,numbering:"I")
  counter(page).update(1)
  let abstract(c,en:false)={
    let f=if en{latin-serif}else{face}
    let labels=if en{("Abstract: ","Keywords: ","Classification: ")}else{("摘要：","关键词：","分类号：")}
    let bold(s)=text(font:if en{latin-serif}else{hei},weight:"bold",s)
    let xs=parts(c)
    marker(if en{[Abstract]}else{[摘要]})
    set text(font:f,lang:if en{"en"}else{"zh"})
    v(22pt);center-text(if en and en-title!=""{en-title}else{zh-title},n:18pt,f:if en{f}else{hei},w:"bold");v(22pt)
    {
      set par(first-line-indent:(amount:2em,all:false))
      bold(labels.at(0)); xs.join()
    }
    let keywords=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keywords.len()>0{context{
      set par(first-line-indent:0pt,hanging-indent:measure(bold(labels.at(1))).width)
      [#bold(labels.at(1))#keywords.join(if en{"; "}else{"；"})]
    }}
    let item=g(if en{"udc"}else{"classification"})
    if item!=""{block({set par(first-line-indent:0pt);[#bold(labels.at(2))#item]})}
  }
  if "abstract" in slots{abstract(slots.abstract)}
  if "abstract-en" in slots{next();abstract(slots.at("abstract-en"),en:true)}
  let body=parts(slots.body)
  if body.any(chapter){
    odd();[#metadata(none)<ysu-toc>];center-text([目次],n:18pt,f:hei,w:"bold");v(22pt)
    show outline.entry:it=>link(it.element.location(),{
      set text(font:if it.level==1{hei}else{face},size:12pt)
      set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
      it.indented(if it.prefix()==none{none}else{[#it.prefix()#h(1em)]},[
        #it.body()#h(.24em)#box(width:1fr,repeat[·])#h(.24em)#it.page()
      ])
    })
    outline(title:none,depth:3,indent:2em)
  }
  if "symbols" in slots{next();v(22pt);heading([物理量名称及符号表],numbering:none);slots.symbols}
  odd()
  set page(..geo,header:running,header-ascent:0pt,footer:fol("1"),footer-descent:footer-descent,numbering:"1")
  counter(page).update(1); counter(heading).update(0)
  set footnote(numbering:n=>if n<=20{str.from-unicode(9311+n)}else{str(n)})
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],gap:5.5pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:0pt,below:11pt)
  show figure.where(kind:table):set block(above:11pt,below:11pt)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  let ch=counter("ysu-chapter")
  let ap=counter("ysu-appendix")
  let render(items,i,app:false)={
    let num(n)=numbering(if app{"A-1"}else{"1-1"},i,n)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    set math.equation(numbering:n=>[(#num(n))],number-align:right,supplement:[式])
    items.join()
  }
  let en-caption(fg,key,word)=context{
    if phd and fg.numbering!=none{
      let kind=figure.where(kind:fg.kind)
      let j=query(kind).position(y=>y.location()==fg.location())
      let extra=g(key).split("\n").at(j,default:"")
      let n=counter(kind).at(fg.location()).first()
      if extra!=""{center-text([#word #numbering(fg.numbering,n)#h(1em)#extra],n:10.5pt,f:latin-serif)}
    }
  }
  show figure.where(kind:image):fg=>{
    show figure.caption: cp=>[#cp#en-caption(fg,"figures_en","Figure")]
    fg
  }
  show figure.where(kind:table):fg=>{
    show figure.caption: cp=>[#cp#en-caption(fg,"tables_en","Table")]
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hdr.children.len()
        let continued=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          let x=fg.location()
          let a=ap.at(x).first()
          let i=counter(figure.where(kind:table)).at(x).first()
          let num=if a>0{numbering("A-1",a,i)}else{numbering("1-1",calc.max(1,ch.at(x).first()),i)}
          v(11pt);block(width:100%,inset:(bottom:5pt),align(center,[表 #num（续）]))
        })
        table(columns:it.columns,rows:it.rows,inset:it.inset,align:it.align,
          table.header(continued,table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.6pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    fg
  }
  let restart()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
  }
  let chapter-start(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((j,_))=>j)
  let bx=chapter-start(body)
  if bx.len()==0{render(body,1)}
  else{
    render(body.slice(0,bx.first()),1)
    for (j,k) in bx.enumerate(){
      if j>0{next()}
      v(22pt);ch.step();restart()
      render(body.slice(k,bx.at(j + 1,default:body.len())),j + 1)
    }
  }
  let section(t,c)={next();v(22pt);heading(t,numbering:none);c}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:11.5pt,entry-spacing:11.5pt))
  }
  if "appendix" in slots{
    let ax=parts(slots.appendix)
    let indexes=chapter-start(ax)
    let sub(x)=if x.func()==heading{{set heading(numbering:"A.1");x}}else{x}
    if indexes.len()==0{ap.update(1);restart();section([附录 A],render(ax.map(sub),1,app:true))}
    else{
      for (j,k) in indexes.enumerate(){
        let a=j + 1
        next();v(22pt);ap.update(a);restart();counter(heading).update((a,0))
        let prefix=if j==0{ax.slice(0,k)}else{()}

        original-heading(ax.at(k),[附录 #numbering("A",a)#h(1em)#ax.at(k).body])
        render((prefix+ax.slice(k + 1,indexes.at(j + 1,default:ax.len()))).map(sub),a,app:true)
      }
    }
  }
  let product=slots.at(if blind{"publications-blind"}else{"publications"},default:none)
  if product!=none{section([攻读#level 学位期间取得的成果],product)}
  if "index" in slots{section([索引],slots.index)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  if phd and not blind and g("print_spine",d:false)==true{
    let upright(x)=stack(dir:ttb,spacing:1pt,..x.clusters().map(q=>text(font:hei,size:12pt,q)))
    bare(align(center+horizon,stack(dir:ttb,spacing:16pt,upright(meta.title),upright("燕山大学"))))
  }
}
