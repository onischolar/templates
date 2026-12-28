#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let priv(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let doctorate=g("doctor")==true or g("practicing_doctor")==true
  let pro=g("professional")==true or g("practicing_doctor")==true
  let kind=if doctorate{"博士"}else{"硕士"}
  let field-face=(..latin-serif,..zh-serif)
  let bold-face=(..latin-serif,..zh-sans)
  let base=(paper:"a4",margin:(x:30mm,y:25.4mm))
  let next()=pagebreak(weak:true)
  let ink(c,n:12pt,font:field-face,weight:"regular")=text(c,size:n,font:font,weight:weight)
  let ct(c,n:14pt,font:bold-face,weight:"bold")=block(width:100%,align(center,ink(c,n:n,font:font,weight:weight)))
  let fixed(c,fill:white)=page(..base,header:none,footer:none,numbering:none,fill:fill,c)
  let line(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),align(center,c))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:field-face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not b and g("spine_only")==true{
    let vertical(x)=stack(dir:ttb,spacing:2pt,..x.clusters().map(c=>ink(c,n:14pt)))
    return fixed(align(center+horizon,stack(dir:ttb,spacing:16mm,vertical(str(meta.title)),vertical(names.join("、")),vertical(g("date")))))
  }
  if priv("cover_pdf")!=""{oni-embed-pdf-pages(priv("cover_pdf"),pages:(1,))}
  else {fixed({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    grid(columns:(1fr,1fr),[分类号：#g("classification")],align(right,[单位代码：10343]),[],align(right,[学　号：#priv("student_id")]))
    v(39pt)
    ct(if doctorate and g("practicing_doctor")==true{[在职临床医师申请博士专业学位论文]}else{[#kind#[]学位论文]},n:if g("practicing_doctor")==true{24pt}else{27pt})
    v(51pt)
    grid(columns:(70pt,1fr),align:left+horizon,[论文题目：],line(ink(meta.title,n:16pt,weight:"bold")))
    v(1fr)
    let fs=((([研究生姓名：]),names.join("、")),([学科专业：],g("discipline")),([类　　型：],if pro{"专业型"}else{"学术型"}),([指导教师：],priv("supervisor")))
    align(center,block(width:135mm,grid(columns:(104pt,1fr),row-gutter:16pt,align:left+horizon,..fs.map(((k,v))=>(ink(k,n:16pt),line(ink(v,n:16pt)))).flatten())))
    v(1fr)
    ct(if b{[二〇二　年　月]}else if g("date")==""{[二〇　　年　月]}else{g("date")},n:16pt,font:field-face,weight:"regular")
    v(30pt)
  },fill:if g("colored_cover")==true{if doctorate{rgb("f6eccd")}else{rgb("d9edf8")}}else{white})}
  if not b{
    if priv("committee_pdf")!=""{oni-embed-pdf-pages(priv("committee_pdf"),pages:(1,))}
    else if "committee" in slots {fixed({
      set par(first-line-indent:0pt,spacing:10pt,justify:false)
      v(55pt);[论文题目：#meta.title];v(93pt)
      if g("chair")!=""{block([答辩委员会主席：#g("chair")])}
      block([答辩委员会委员：])
      slots.committee
      v(1fr)
      [论文答辩日期：#g("defence_date")]
    })}
  }
  let levels(..nums)={let ns=nums.pos();if ns.len()<=1{[]}else{numbering("1.1",..ns.slice(1))}}
  set heading(numbering:levels)
  show heading: hd=>context{
    let d=hd.level
    let size=if d<=2{14pt}else{12pt}
    let content=if hd.numbering==none or d==1{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.6em)#hd.body]}
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    block(width:100%,sticky:true,above:if d==1{0pt}else{7pt},below:if d==1{20pt}else{7pt},
      align(if d==1{center}else{left},ink(content,n:size,font:bold-face,weight:"bold")))
  }
  let section-title(label)=heading(label,numbering:none)
  let sec(label,doc)={next();let intro-content=doc
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{section-title(label);intro-content}}
  let kids(x)=if x.func()==[].func(){x.children}else{(x,)}
  let split(x)=x.func()==heading and x.depth==1
  let body=kids(slots.body)
  let foil=align(center,ink(context counter(page).display("1"),n:10.5pt,font:latin-serif))
  set page(..base,numbering:"1",footer:foil,footer-descent:12pt)
  counter(page).update(1)
  if body.any(split) or "abstract" in slots or "review" in slots{
    ct([目　录],n:16pt);v(18pt)
    show outline.entry: it=> {
      set text(font:(..latin-serif,..zh-kai),size:14pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      link(it.element.location(),it.indented(if it.prefix()==none{[]}else{it.prefix()},[
        #it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#it.page()
      ]))
    }
    outline(title:none,depth:3,indent:1em);next()
  }
  let head=[温州医科大学#kind#[]学位论文]
  set page(..base,numbering:"1",footer:foil,footer-descent:12pt,header-ascent:12pt,
    header:context {counter(footnote).update(0);align(center,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),ink(head,n:10.5pt)))})
  if "symbols" in slots{sec([缩略词表],slots.symbols);next()}
  let marker(label)=place(top+left,{show heading:hide;heading(label,numbering:none,bookmarked:true,outlined:true)})
  if "abstract" in slots{
    marker([中文摘要]);ct(meta.title,n:16pt);v(20pt);ct([摘　要]);v(20pt)
    {show figure.where(kind: image): set figure(alt:"摘要中的图未排入。")
      show figure.where(kind: table): set figure(alt:"摘要中的表未排入。")
      show figure.where(kind: image): _ => block(width:100%,above:4pt,below:4pt,[此版式摘要不排图，请移至正文。])
      show figure.where(kind: table): _ => block(width:100%,above:4pt,below:4pt,[此版式摘要不排表，请移至正文。])
      show image: _ => block(width:100%,above:4pt,below:4pt,[此版式摘要不排图，请移至正文。]);
      let omitted-raw-table=label("oni-abstract-raw-table-0")
      show table: _ => [#metadata(none)#omitted-raw-table]
      slots.abstract
      context if query(omitted-raw-table).len()>0 {
        block(width:100%,above:4pt,below:4pt,[此版式摘要不排无题表，请移至正文。])
      }
    }
    if meta.keywords_list.len()>0{v(16pt);block({set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
    next()
  }
  if "abstract-en" in slots{
    marker([英文摘要]);if g("title_en")!=""{ct(g("title_en"),n:16pt,font:latin-serif);v(20pt)}
    ct([Abstract],font:latin-serif);v(20pt)
    set text(font:latin-serif)
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
      show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
      show figure.where(kind: image): _ => block(width:100%,above:4pt,below:4pt,[Figure omitted from the abstract in this format. Move it to the main text.])
      show figure.where(kind: table): _ => block(width:100%,above:4pt,below:4pt,[Table omitted from the abstract in this format. Move it to the main text.])
      show image: _ => block(width:100%,above:4pt,below:4pt,[Figure omitted from the abstract in this format. Move it to the main text.]);
      let omitted-raw-table=label("oni-abstract-raw-table-1")
      show table: _ => [#metadata(none)#omitted-raw-table]
    slots.at("abstract-en")
    context if query(omitted-raw-table).len()>0 {
      block(width:100%,above:4pt,below:4pt,[Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
    if meta.keywords_en_list.len()>0{v(16pt);block({set par(first-line-indent:0pt);[#strong[Key Words: ]#meta.keywords_en_list.join("; ")]})}
    next()
  }
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:field-face)
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table): fg=>context{
    show table: it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hdr.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none and fg.numbering!=none{
          let num=numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))
          ct([表 #num（续） #fg.caption.body],n:10.5pt,font:field-face,weight:"regular");v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..hdr.children,table.hline(stroke:.6pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    fg
  }
  set math.equation(numbering:"(1)",number-align:right)
  let ixs=body.enumerate().filter(((_,e))=>split(e)).map(((i,_))=>i)
  for k in ("introduction","methods","results","discussion","conclusion"){
    if k in slots{
      let labels=(introduction:[引　言],methods:[材料与方法],results:[结　果],discussion:[分析与讨论],conclusion:[小　结])
      sec(labels.at(k),slots.at(k))
    }
  }
  if ixs.len()==0 {slots.body}
  else{
    for x in body.slice(0,ixs.first()){x}
    for (j,i) in ixs.enumerate(){
      if j>0{next()}
      for x in body.slice(i,ixs.at(j+1,default:body.len())){x}
    }
  }
  if slots.at("bibliography", default: none) not in (none, []){
    next();marker([参考文献]);ct([参考文献],n:10.5pt);v(20pt)
    render-bib(slots.bibliography,size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)
  }
  if "appendix" in slots {sec([附　录],slots.appendix)}
  if not b and "publications" in slots {sec([在校期间发表的文章],slots.publications)}
  if not b and "acknowledgements" in slots {sec([致　谢],slots.acknowledgements)}
  if "review" in slots {
    sec([综　述],slots.review)
    if "review-references" in slots{
      v(20pt);ct([参考文献],n:10.5pt);v(20pt)
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
      slots.at("review-references")
    }
  }
  if not b{
    if priv("declaration_pdf")!=""{oni-embed-pdf-pages(priv("declaration_pdf"),pages:(1,))}
    else{
      next();section-title([独创性声明])
      [本人所呈交的学位论文是我在导师的指导下进行的研究工作及取得的研究成果。据我所知，除文中已经注明引用的内容外，本论文不包含其他个人已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中作了明确说明并表示谢意。]
      v(16pt);align(right,ink([作者签名：　　　　　　　　日期：　　　　　　　　],font:zh-fangsong))
      v(1fr)
      ct([关于学位论文使用授权声明]);v(20pt)
      [本人完全了解温州医科大学有关保留、使用学位论文的规定，学校有权保留学位论文并向国家主管部门或其指定机构送交论文的电子版和纸质版。有权将学位论文用于非赢利目的的少量复制并允许论文进入学校图书馆被查阅。有权将学位论文的内容编入有关数据库进行检索。有权将学位论文的标题和摘要汇编出版。保密的学位论文在解密后适用本规定。]
      v(16pt)
      align(center,grid(columns:(1fr,1fr),row-gutter:16pt,[学位论文作者签名：],[导师签名：],[日　　　　期：],[日　　　　期：]))
      v(50pt)
    }
  }
}
