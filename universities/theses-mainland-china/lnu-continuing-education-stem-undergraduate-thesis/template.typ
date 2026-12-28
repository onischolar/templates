#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let stem=true
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let private(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let f=(..latin-serif,..zh-serif)
  let cn=(..zh-serif,..latin-serif)
  let he=(..zh-sans,..latin-serif)
  let next()=pagebreak(weak:true)
  let sheet=(paper:"a4",margin:(left:30mm,right:if stem{25mm}else{20mm},top:25mm,bottom:if stem{25mm}else{20mm}))
  let t(x,s:12pt,font:f,w:"regular")=text(x,font:font,size:s,weight:w)
  let ct(x,s:16pt,font:he,w:"bold")=block(width:100%,align(center,t(x,s:s,font:font,w:w)))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:2em,all:true),justify:true)
  let cover=context {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    let line(x,s:if stem{16pt}else{14pt})=block(width:100%,inset:(bottom:2.5pt),stroke:(bottom:1.4pt),align(center,t(x,s:s,font:cn,w:"bold")))
    let fields=(
      ([题　　目：],meta.title),([论文研究方向：],g("direction")),([学　　院：],[继续教育学院]),
      ([校外教学点：],private("teaching_point")),([专　　业：],g("major")),([学　　号：],private("student_id")),
      ([姓　　名：],names.join("、")),([指导教师：],private("advisor")),([完成日期：],private("month")),
    )
    let details=block(width:410pt,grid(columns:(113pt,1fr),row-gutter:11pt,align:left+horizon,
      ..fields.enumerate().map(((i,p))=>(t(p.at(0),s:if stem or i==0{16pt}else{14pt},font:cn,w:"bold"),line(p.at(1),s:if i==0{16pt}else if i==8{12pt}else if stem{16pt}else{14pt}))).flatten()))
    let excess=calc.max(0pt,measure(details,width:410pt).height - 257pt)
    let top=calc.max(28pt,72pt - excess)
    let more=calc.max(0pt,excess - 44pt)
    v(top)
    align(center,image("mark.png",width:240pt))
    v(calc.max(8pt,43pt - more))
    align(center,image("degree.png",width:370pt))
    v(calc.max(5pt,(if str(meta.title).clusters().len()>35{29pt}else{44pt}) - calc.max(0pt,more - 35pt)))
    align(center,image("emblem.png",width:184pt))
    v(if str(meta.title).clusters().len()>35{3pt}else{11pt})
    align(center,details)
  }
  if private("cover_pdf")!=""{oni-embed-pdf-pages(private("cover_pdf"),pages:(1,))}
  else{page(paper:"a4",margin:0pt,numbering:none,header:none,footer:none,cover)}
  if not b{
    for (k,title) in (("integrity","诚信承诺书"),("authorization","论文使用授权的说明")){
        if private(k+"_pdf")!=""{oni-embed-pdf-pages(private(k+"_pdf"),pages:(1,))}
        else if k in slots{page(..sheet,numbering:none,header:none,footer:none,{
          ct(title);v(11pt)
          slots.at(k)
        })}
    }
  }
  let roman=align(center,t(context counter(page).display("I"),s:10.5pt,font:latin-serif))
  let folio=context {counter(footnote).update(0);align(center,t([—#counter(page).display("1")—],s:10.5pt,font:cn))}
  let title-no(..n)={
    let ns=n.pos()
    let i=ns.last()
    if stem{
      if ns.len()==1{[第 #i 章]}
      else{numbering("1.1",..ns)}
    }else{
      if ns.len()==1{[#numbering("一",i)、]}else if ns.len()==2{[（#numbering("一",i)）]}
      else if ns.len()==3{[#i.]}else{[（#i）]}
    }
  }
  set heading(numbering:title-no)
  show heading: hd=>context {
    let d=hd.level
    let fragile=hd.numbering==none
    let n=if fragile{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#if stem{h(.65em)}]}
    let tag=if d==1{16pt}else if d<=3{14pt}else{12pt}
    set par(first-line-indent:0pt,leading:7.8pt,spacing:7.8pt,justify:false)
    block(width:100%,sticky:true,above:if fragile{0pt}else{11.7pt},below:11.7pt,
      align(if fragile or (stem and d==1){center}else{left},t(n+hd.body,s:tag,font:he,w:"bold")))
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let outlineable(c)=c.func()==heading
  let body=nodes(slots.body)
  set footnote(numbering:n=>numbering("①",n))
  show footnote.entry:set text(size:10.5pt,font:f)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let special(label)=heading(label,numbering:none,outlined:true)
  set page(..sheet,numbering:none,header:none,footer:roman,footer-descent:18pt)
  counter(page).update(1)
  if "abstract" in slots{
    special([摘　要])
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
    if meta.keywords_list.len()>0{
      v(1fr,weak:true)
      block(breakable:false,{set par(first-line-indent:0pt);[ #t([关键词：],font:he,w:"bold")#meta.keywords_list.join("；")]})
    }
    next()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif)
    set par(leading:3.6pt,spacing:3.6pt,first-line-indent:(amount:1em,all:true))
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
      show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
      show figure.where(kind: image): _ => block(width:100%,above:4pt,below:4pt,[Figure omitted from the abstract in this format. Move it to the main text.])
      show figure.where(kind: table): _ => block(width:100%,above:4pt,below:4pt,[Table omitted from the abstract in this format. Move it to the main text.])
      show image: _ => block(width:100%,above:4pt,below:4pt,[Figure omitted from the abstract in this format. Move it to the main text.]);
      let omitted-raw-table=label("oni-abstract-raw-table-1")
      show table: _ => [#metadata(none)#omitted-raw-table]
    ct([Abstract],font:latin-serif);v(11pt)
    if g("title_en")!=""{ct(g("title_en"),s:12pt,font:latin-serif);v(8pt)}
    slots.at("abstract-en")
    context if query(omitted-raw-table).len()>0 {
      block(width:100%,above:4pt,below:4pt,[Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
    if meta.keywords_en_list.len()>0{
      v(1fr,weak:true)
      block(breakable:false,{set par(first-line-indent:0pt);[#t([Key words: ],s:14pt,font:latin-serif,w:"bold")#meta.keywords_en_list.join("；")]})
    }
    next()
  }
  if body.any(outlineable) or "introduction" in slots{
    set page(..sheet,numbering:none,header:none,footer:none)
    ct([目　录]);v(11pt)
    show outline.entry: it=>{
      let depth=it.level
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      set text(font:if depth==1{he}else{f},size:if depth==1{14pt}else{12pt},weight:if depth==1{"bold"}else{"regular"})
      link(it.element.location(), it.indented(it.prefix(),[
        #it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#context {
          let loc=it.element.location()
          let m=query(<lnu-ce-body>).first().location()
          let k=if loc.page() < m.page(){"I"}else{"1"}
          numbering(k,..counter(page).at(loc))
        }
      ]))
    }
    outline(title:none,depth:4,indent:11pt)
    if g("figure_list")==true{next();ct([插图清单]);outline(title:none,target:figure.where(kind:image))}
    if g("table_list")==true{next();ct([附表清单]);outline(title:none,target:figure.where(kind:table))}
    next()
  }
  set page(..sheet,numbering:none,header:none,footer:folio,footer-descent:18pt)
  counter(page).update(1)
  [#metadata(none)<lnu-ce-body>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:f)
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt,font:f)
  show table:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show figure.where(kind:image): fg=>{
    set block(above:15.6pt,below:15.6pt)
    fg
  }
  show figure.where(kind:table): fg=>context {
    set block(above:15.6pt,below:15.6pt)
    show table: it=>{
      let hd=it.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let cols=hd.children.len()
        let continued=table.cell(colspan:cols,inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none and fg.numbering!=none{
          let n=numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))
          block(above:0pt,below:0pt,inset:(bottom:6pt),ct([续表 #n #h(.5em)#fg.caption.body],s:10.5pt,font:f,w:"regular"))
        })
        table(columns:(1fr,)*cols,table.header(continued,table.hline(stroke:.6pt),..hd.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:.6pt))
      }else{it}
    }
    fg
  }
  let fno(kind)=figure.where(kind:kind)
  let is-top(n)=n.func()==heading and n.depth==1
  let render(xs,chapter,appendix:false)={
    for k in (image,table){counter(fno(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let num(i)=if appendix{numbering("一",i)}else{numbering("1.1",chapter,i)}
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    set math.equation(numbering:i=>[(#num(i))],number-align:right)
    for item in xs{item}
  }
  let parts=body.enumerate().filter(((_,element))=>is-top(element)).map(((i,_))=>i)
  let ownintro=if parts.len()>0{body.at(parts.first()).body in ([序言],[序　言],"序言")}else{false}
  let opening=if parts.len()>0{body.slice(0,parts.first())}else{()}
  let marker=context []
  let authored(item)={
    let kind=item.func()
    if kind==[].func(){item.children.any(authored)}
    else{kind not in (marker.func(),metadata,[ ].func(),parbreak,linebreak)}
  }
  if "introduction" in slots{
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{special([序　言]);intro-content}
  }else if opening.any(authored) or ownintro{
    special([序　言])
    for item in opening{item}
    if ownintro{for item in body.slice(parts.first()+1,parts.at(1,default:body.len())){item}}
  }
  if parts.len()==0{
    render(body,1)
  }else{
    if ownintro{parts=parts.slice(1)}
    for (ix,i) in parts.enumerate(){
      if stem or ix==0{next()}
      render(body.slice(i,parts.at(ix+1,default:body.len())),ix+1)
    }
  }
  if "conclusion" in slots{
    let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      next();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { next();special([结论与建议]);slots.conclusion }
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    next();special([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:9.9pt,entry-spacing:9.9pt)
  }
  if "appendix" in slots{
    next();special([附　录])
    set heading(numbering:none)
    render(nodes(slots.appendix),1,appendix:true)
  }
  if not b and "acknowledgements" in slots{
    next();special([致　谢])
    set text(font:(..latin-serif,..zh-fangsong))
    slots.acknowledgements
    if names.len()>0 or g("thanks_place_date")!=""{
      v(18pt);align(right,{if names.len()>0{block(names.join("、"))};if g("thanks_place_date")!=""{block(g("thanks_place_date"))}})
    }
  }
}
