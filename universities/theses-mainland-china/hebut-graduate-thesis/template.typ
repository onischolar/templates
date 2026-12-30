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

  let mpa=false
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let phd=not mpa and g("doctoral")==true
  let prof=mpa or g("professional")==true
  let degree=if phd{"博士"}else{"硕士"}
  let school=if blind{""}else{"河北工业大学"}
  let major-tag=if prof{"专业学位领域"}else{"学科（专业）"}
  let category-tag=if prof{"专业学位类别"}else{"学科门类"}
  let category=if mpa{"公共管理硕士"}else{g("discipline")}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let en=if blind{""}else{g("author_en")}
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(x:27mm,top:34mm,bottom:25mm))
  let fmt(c,n:12pt,f:face,w:"regular")=text(c,font:f,size:n,weight:w)
  let line-center(c,n:18pt,f:zh-sans,w:"bold")=block(width:100%,align(center,{
    set par(first-line-indent:0pt,leading:n * .25,spacing:n * .25,justify:false)
    fmt(c,n:n,f:f,w:w)
  }))
  let leaf(c)=page(..base,header:none,footer:none,numbering:none,c)
  let blank()=page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,[])
  let odd-start()={
    [#metadata(none)<hebut-g-prev>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<hebut-g-next>]
  }
  let blank-back(n)=calc.even(n) and query(<hebut-g-prev>).zip(query(<hebut-g-next>)).any(((a,b))=>
    a.location().page() < n and n < b.location().page())
  let next-page()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(c)=c.func()==heading and c.depth==1
  let bs=nodes(slots.body)
  let hno(..nums)={
    let n=nums.pos()
    if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  if not blind and g("spine_only")==true{
    let mm-size=meta.at("spine_width_mm",default:20)
    let width=if mm-size==none{20mm}else{calc.max(mm-size,14) * 1mm}
    let upright(v)=stack(dir:ttb,..str(v).clusters().map(c=>box(height:14pt,fmt(str(c),n:14pt,f:zh-fangsong))))
    let split(v)=str(v).clusters().chunks(44).map(a=>upright(a.join()))
    return page(width:width,height:297mm,margin:(x:2mm,y:9mm),numbering:none,align(center+horizon,stack(dir:ttb,spacing:14mm,
      stack(dir:rtl,spacing:1mm,..split(meta.title)),stack(dir:rtl,spacing:1mm,..split(names.join("、"))))))
  }
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:hno)
  show heading:hd=>{
    let d=hd.level
    let size=(18pt,16pt,14pt,12pt).at(d - 1,default:12pt)
    let gap=(15pt,12pt,6pt,6pt).at(d - 1,default:6pt)
    let words=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(1em)#hd.body]}
    set par(first-line-indent:0pt,leading:size * .25,spacing:size * .25,justify:false)
    block(width:100%,sticky:true,above:gap,below:gap,align(if d==1{center}else{left},
      fmt(words,n:size,f:if d<=2{zh-sans}else{face},w:if d<=3{"bold"}else{"regular"})))
  }
  let sec(t)=heading(t,numbering:none)
  let form(fields,f:face,w:110mm,n:12pt)=align(center,block(width:w,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    grid(columns:(40mm,1fr),column-gutter:2mm,row-gutter:7pt,align:left+horizon,
      ..fields.map(((k,v))=>(fmt(k,f:f,n:n),fmt(v,f:f,n:n))).flatten())
  }))
  if not blind{
    if p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
    else{
      let img=if phd{"doctor.png"}else if prof{"professional.png"}else{"academic.png"}
      page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,{
        place(top+left,image(img,width:210mm,height:297mm,fit:"stretch"))
        v(121mm);pad(x:30mm,line-center(meta.title,n:20pt,f:zh-serif))
        v(1fr)
        form((([学　　院：],g("college")),
          ..if prof{(([学位类别：],category),([领　　域：],g("major")))}else{(([学科专业：],g("major")),)},
          ([论文作者：],names.join("、")),([指导教师：],p("advisor")),
          ..if p("coadvisor")!=""{(([合作导师：],p("coadvisor")),)}else{()}),f:zh-kai,w:112mm,n:14pt)
        v(6mm);line-center(p("cover_date"),n:12pt,f:zh-kai,w:"regular");v(22mm)
      })
    }
    blank()
  }
  leaf({
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if not blind and p("student_id")!=""{fmt([编号：#p("student_id")],n:10.5pt)}
    v(24mm)
    if not blind{line-center(if mpa{[河北工业大学公共管理硕士（MPA）学位论文]}else{[#school#degree#[]学位论文]},n:18pt,f:zh-serif)}
    v(14mm);line-center(meta.title,n:22pt,f:zh-serif);v(1fr)
    form((([论 文 作 者：],if blind{g("review_number")}else{names.join("、")}),
      ([学 生 类 别：],g("student_category")),([#category-tag #[:]],category),([#major-tag #[:]],g("major")),
      ..if not blind{(([指 导 教 师：],p("advisor")),([职　　　称：],p("advisor_title")),
         ..if p("coadvisor")!=""{(([合 作 导 师：],p("coadvisor")),)}else{()})}else{()}))
    v(1fr);line-center(p("date"),n:14pt,f:zh-serif,w:"regular")
    if p("funding")!=""{v(7mm);fmt([资助项目：#p("funding")],n:10.5pt)}
  })
  blank()
  if g("title_en")!=""{
    leaf({
      let t(c,n:14pt,w:"regular")=line-center(c,n:n,f:latin-serif,w:w)
      v(15mm)
      if not blind{
        t(if phd{[Dissertation Submitted to]}else{[Thesis Submitted to]})
        t([Hebei University of Technology]);t([for])
        t(if phd{[The Doctor Degree in]}else if prof{[The Professional Master Degree in]}else{[The Master Degree in]})
      }
      t(if mpa{[Public Administration]}else{g("major_en")});v(14mm)
      t(g("title_en"),n:22pt,w:"bold");v(1fr)
      if not blind{t([By]);t(if en!=""{en}else{names.join(", ")});v(9mm);t([Supervisor: #p("advisor_en")])}
      else if g("review_number")!=""{t([By #g("review_number")])}
      v(1fr);t(p("date_en"))
      if p("funding_en")!=""{v(9mm);t(p("funding_en"),n:10.5pt)}
    })
    blank()
  }
  if not blind{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{leaf({
      let sig(c)=[#c #line(length:24mm,stroke:.4pt)　日期：#line(length:34mm,stroke:.4pt)]
      set par(leading:8pt,spacing:8pt)
      line-center([原创性声明],n:16pt,f:zh-serif);v(12pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师指导下，进行研究工作所取得的成果。除文中已经注明引用的内容外，本学位论文不包含任何他人或集体已经发表的作品内容，也不包含本人为获得其他学位而使用过的材料。对本论文所涉及的研究工作做出贡献的其他个人或集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。]
      v(9mm);align(center,sig([学位论文作者签名：]));v(12mm)
      line-center([关于学位论文版权使用授权的说明],n:16pt,f:zh-serif);v(12pt)
      [本人完全了解河北工业大学关于收集、保存、使用学位论文的以下规定：学校有权采用影印、缩印、扫描、数字化或其它手段保存论文；学校有权提供本学位论文全文或者部分内容的阅览服务；学校有权将学位论文的全部或部分内容编入有关数据库进行检索、交流；学校有权向国家有关部门或者机构送交论文的复印件和电子版。]
      parbreak();[（保密的学位论文在解密后适用本授权说明）]
      v(9mm);align(center,sig([学位论文作者签名：]));v(6mm);align(center,sig([导师签名：]))
    })}
    blank()
    if p("decision_pdf")!=""{oni-embed-pdf-pages(p("decision_pdf"),pages:(1,));blank()}
    if p("ai_pdf")!=""{oni-embed-pdf-pages(p("ai_pdf"),pages:(1,));blank()}
  }
  let folio(k)=context{
    let i=here().page()
    if not blank-back(i){
      align(if calc.odd(i){right}else{left},fmt(
        if k=="1"{[-#counter(page).display(k)-]}else{counter(page).display(k)},n:10.5pt,f:latin-serif))
    }
  }
  let front(t,c,f:zh-sans)={
    odd-start();v(15pt);line-center(t,f:f);v(15pt);c
  }
  set page(..base,header:none,footer:folio("I"),footer-descent:3mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    v(15pt);line-center([摘　　要]);v(15pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(15pt);block({set par(first-line-indent:0pt);[#strong([关键词])：#meta.keywords_list.join("；")]})}
  }
  if "abstract-en" in slots{
    next-page();v(15pt);line-center([ABSTRACT],f:latin-serif);v(15pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(15pt);block({set par(first-line-indent:0pt);[#strong([Key words]): #meta.keywords_en_list.join("; ")]})}
  }
  if bs.any(chapter){front([目　　录],{
    show outline.entry:it=>{
      let loc=it.element.location()
      set text(font:if it.level==1{zh-sans}else{face},size:12pt)
      link(loc,it.indented(if it.prefix()!=none{[#it.prefix()#h(1em)]},[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context fmt(numbering("1",..counter(page).at(loc)),f:latin-serif)
      ]))
    }
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    outline(title:none,depth:3,indent:2em)
  })}
  if g("list_figures")==true{front([插图清单],outline(title:none,target:figure.where(kind:image)))}
  if g("list_tables")==true{front([附表清单],outline(title:none,target:figure.where(kind:table)))}
  if "symbols" in slots{front([注释表],slots.symbols)}
  odd-start()
  let running=context {
    let i=here().page()
    if not blank-back(i) {
      if not blind or calc.even(i){
        let caption=if calc.odd(i){[#school#degree#[]学位论文]}else{meta.title}
        line-center(caption,n:10.5pt,f:zh-serif,w:"regular")
        v(1pt);line(length:100%,stroke:.5pt);v(1pt);line(length:100%,stroke:.5pt)
      }
    }
  }
  set page(..base,header:context {counter(footnote).update(0);running},header-ascent:9mm,
    footer:folio("1"),footer-descent:3mm,numbering:none)
  counter(page).update(1)
  let enc(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  set footnote(numbering:enc)
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>context{
    let loc=it.note.location()
    block(breakable:false,[#link(loc,enc(counter(footnote).at(loc).first()))#h(.4em)#it.note.body])
  }
  show footnote.entry:set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt,justify:true)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2.6pt,justify:false)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let fo(kind)=figure.where(kind:kind)
  let sequence(kind,pos)=query(fo(kind)).position(x=>x.location()==pos) + 1
  let read(k,n)=g(k).split("\n").at(n - 1,default:"")
  let number(f)=numbering(f.numbering,..counter(fo(f.kind)).at(f.location()))
  let trans(f,txt)=context if f.caption!=none and f.numbering!=none{
    let label=if f.kind==image{"Figure"}else{"Table"}
    line-center([#label #number(f)#h(1em)#txt],n:10.5pt,f:latin-serif,w:"regular")
  }
  show figure.where(kind:image):fg=>context{
    show block.where(above:.35em):it=>if it.body.func()==align{it}else{trans(fg,it.body)}
    show grid:it=>{show block.where(above:.35em):ex=>block(above:4pt,ex.body);it}
    let en=read("figures_en",sequence(image,fg.location()))
    align(center,block(width:96%,{fg;if en!=""{trans(fg,en)};v(6pt)}))
  }
  let chart(fg)=context{
    let token=("hebut-table-start",fg.location());let i=sequence(table,fg.location())
    let en=read("tables_en",i)
    let unit=read("table_units",i)
    let n=if fg.numbering!=none{number(fg)}else{[]}
    let extra=if fg.body.func()==[].func(){fg.body.children.last(default:[])}else{[]}
    show figure.caption.where(position:top):c=>{
      metadata(token);c
      {show block.where(above:.35em):it=>if it.body.func()!=align{trans(fg,it.body)};extra}
      if en!=""{trans(fg,en)}
      if unit!=""{align(right,fmt(unit,n:10.5pt))}
    }
    show block.where(above:.35em):it=>if it.body.func()==align{it}
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let cols=hdr.children.len()
        let cont=table.cell(colspan:cols,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and fg.caption!=none{
            line-center([表 #n（续）#h(1em)#fg.caption.body],n:10.5pt,f:face,w:"regular")
            if unit!=""{align(right,fmt(unit,n:10.5pt))};v(4pt)
          }
        })
        table(columns:(1fr,)*cols,table.header(cont,table.hline(stroke:1.5pt),..hdr.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    fg
  }
  show figure.where(kind:table):fg=>chart(fg)
  let render(c,prefix,app:false)={
    for k in (image,table){counter(fo(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+if app{str(i)}else{"."+str(i)}
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")",number-align:right)
    for x in c{x}
  }
  let marks(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let ix=marks(bs)
  if ix.len()==0{render(bs,"1")}
  else{
    for x in bs.slice(0,ix.first()){x}
    for (a,k) in ix.enumerate(){
      if a>0{if mpa{odd-start()}else{next-page()}}
      render(bs.slice(k,ix.at(a + 1,default:bs.len())),str(a + 1))
    }
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    odd-start();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:2.6pt,entry-spacing:2.6pt)
  }
  let appendices()=if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let ax=marks(xs)
    if ax.len()==0{odd-start();sec([附录A]);render(xs,"A",app:true)}
    else{
      for (i,k) in ax.enumerate(){
        odd-start()
        let n=numbering("A",i + 1)
        let prefix=if i==0 and k>0{xs.slice(0,k)}else{()}
        rehead(xs.at(k),[附录#n#h(1em)#text(size:0pt)[ ]#xs.at(k).body])
        for q in prefix{q};render(xs.slice(k + 1,ax.at(i + 1,default:xs.len())),n,app:true)
      }
    }
  }
  appendices()
  let prod=if blind{slots.at("publications-blind",default:none)}else{slots.at("publications",default:none)}
  if prod not in (none,[]){
    odd-start();sec([攻读学位期间所取得的相关科研成果])
    set text(size:10.5pt);set par(leading:2.6pt,spacing:2.6pt)
    prod
  }
  if not blind and "acknowledgements" in slots{
    odd-start();sec([致　　谢]);set text(font:(..latin-serif,..zh-fangsong));slots.acknowledgements
  }
}
