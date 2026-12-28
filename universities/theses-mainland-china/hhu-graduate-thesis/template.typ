#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let private(k)=if b{""}else{g(k)}
  let phd=g("doctor")==true
  let pro=g("professional")==true
  let paper=g("print_layout")==true and not b
  let degree=if phd{"博士"}else{"硕士"}
  let name=if b{()}else{meta.authors.map(a=>a.name)}
  let f=(..latin-serif,..zh-serif)
  let he=zh-strong
  let sheet=(paper:"a4",margin:(x:27mm,y:25.4mm))
  let next()=pagebreak(weak:true)
  let right-start()={
    [#metadata(none)<hhu-recto-tail>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<hhu-recto-start>]
  }
  let recto-blank(p)=(query(<hhu-recto-tail>).any(e=>e.location().page()==p - 1) and
    query(<hhu-recto-start>).any(e=>e.location().page()==p + 1) and
    not query(<hhu-recto-start>).any(e=>e.location().page()==p))
  let t(c,s:12pt,font:f,w:"regular")=text(c,font:font,size:s,weight:w)
  let ct(c,s:18pt,font:he,w:"bold")=block(width:100%,align(center,t(c,s:s,font:font,w:w)))
  let plain(c)=page(..sheet,numbering:none,header:none,footer:none,{set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false);c})
  let back=page(..sheet,numbering:none,header:none,footer:none,[])
  let lined(c)=block(width:100%,inset:(bottom:2.5pt),stroke:(bottom:.5pt),align(center,c))
  show:oni-academic-defaults
  set document(title:meta.title,author:name)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  if not b and g("spine_only")==true{
    let vert(s)=stack(dir:ttb,spacing:2pt,..s.clusters().map(x=>t(x,s:14pt)))
    return plain(align(center+horizon,stack(dir:ttb,spacing:15mm,vert(str(meta.title)),vert(name.join("、")),vert("河 海 大 学"))))
  }
  if private("cover_pdf")!=""{oni-embed-pdf-pages(private("cover_pdf"),pages:(1,))}
  else{plain({
    set text(size:14pt,font:f)
    grid(columns:(1fr,1fr),row-gutter:8pt,[分类号：#g("classification")],align(right,[学号：#private("student_id")]),
      [U D C：#g("udc")],align(right,[密级：#g("security")]))
    v(37pt)
    let track=if g("part_time")==true{"非全日制"}else{"全日制"}
    ct(if pro{[#track#[]专业学位#degree#[]学位论文]}else{[#degree#[]学位论文]},s:22pt,font:f,w:"regular")
    v(29pt)
    ct(meta.title,s:26pt)
    if g("subtitle")!=""{v(7pt);ct(g("subtitle"),s:20pt)}
    v(32pt);ct(name.join("、"),s:14pt,font:f,w:"regular")
    v(1fr)
    let rows=(
      (if pro{[学校指导教师姓名：]}else{[指导教师姓名：]},private("supervisor")),
      ..if pro{(([基地指导教师姓名：],private("industry_supervisor")),)}else{()},
      ([指导教师单位：],private("supervisor_unit")),([申请学位级别：],g("degree_level")),
      ([专业名称：],g("major")),([论文提交日期：],private("submission_date")),([论文答辩日期：],private("defence_date")),
      ([学位授予单位和日期：],[河 海 大 学　#private("award_date")]),
      ([答辩委员会主席：],private("chair")),([答辩委员会成员：],private("members")),
    )
    align(center,block(width:150mm,grid(columns:(144pt,1fr),row-gutter:6pt,align:left+horizon,
      ..rows.map(((k,v))=>(k,lined(v))).flatten())))
    v(23pt);ct([#private("cover_date")　中 国 · 南 京],s:14pt,font:f,w:"regular")
  })}
  if paper{back}
  plain({
    set text(size:14pt,font:f)
    let cell(k,v)=block(inset:(x:4pt,y:4pt),[#k #v])
    let bw=.6pt
    grid(columns:(1fr,1fr,1fr),stroke:bw,
      cell([分类号(中图法)],g("classification")),cell([UDC(DDC)],g("udc")),cell([密级],g("security")),
      cell([论文作者姓名],name.join("、")),cell([学号],private("student_id")),cell([单位],[河海大学]),
      grid.cell(colspan:3,cell([论文中文题名],meta.title)),grid.cell(colspan:3,cell([论文中文副题名],g("subtitle"))),
      grid.cell(colspan:3,cell([论文英文题名],g("title_en"))),grid.cell(colspan:3,cell([论文英文副题名],g("subtitle_en"))),
      cell([论文语种],g("thesis_lang")),cell([论文摘要语种],g("abstract_lang")),cell([论文字数（万）],g("word_units")),
      grid.cell(colspan:3,cell([论文页数],g("page_count"))),
      grid.cell(colspan:3,cell([论文关键词],meta.keywords_list.join("、"))),
      cell([申请学位级别],g("degree_level")),grid.cell(colspan:2,cell([专业名称],g("major"))),
      grid.cell(colspan:3,cell([研究方向],g("direction"))),
      grid.cell(colspan:2,cell(if pro{[学校指导教师姓名]}else{[指导教师姓名]},private("supervisor"))),cell([指导教师单位],private("supervisor_unit")),
      ..if pro{(grid.cell(colspan:2,cell([校外指导教师姓名],private("industry_supervisor"))),cell([指导教师单位],private("industry_unit")))}else{()},
      grid.cell(colspan:3,cell([论文答辩日期],private("defence_date"))))
  })
  if paper and g("title_en")!=""{back}
  if g("title_en")!=""{plain({
    set text(font:latin-serif)
    v(19pt);ct(g("title_en"),s:22pt,font:latin-serif)
    if g("subtitle_en")!=""{v(5pt);ct(g("subtitle_en"),s:18pt,font:latin-serif)}
    v(1fr)
    for x in ([Dissertation Submitted to],[HoHai University],[In Fulfillment of the Requirement],[For the Degree of],
      [#(if phd{"Doctor"}else{"Master"}) of #g("discipline_en")]){
      ct(x,s:14pt,font:latin-serif,w:"regular");v(4pt)
    }
    if not b{
      v(25pt);ct([By],s:14pt,font:latin-serif)
      ct(if g("author_en")!=""{g("author_en")}else{name.join(", ")},s:14pt,font:latin-serif)
    }
    ct(g("college_en"),s:14pt,font:latin-serif,w:"regular")
    if private("supervisor_en")!=""{v(18pt);ct([Dissertation Supervisor: #private("supervisor_en")],s:14pt,font:latin-serif,w:"regular")}
    v(1fr)
    ct([Nanjing, P. R. China],s:14pt,font:latin-serif,w:"regular")
    ct(private("date_en"),s:14pt,font:latin-serif,w:"regular")
    v(36pt)
  })}
  if not b{
    if paper{back}
    if private("declaration_pdf")!=""{oni-embed-pdf-pages(private("declaration_pdf"),pages:(1,))}
    else{plain({
      set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
      ct([学位论文独创性声明：],s:16pt);v(17pt)
      [本人所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果。与我一同工作的同事对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。如不实，本人负全部责任。]
      v(26pt);align(left,[论文作者(签名)：　　　　　　　　　年　　月　　日])
      v(1fr);ct([学位论文使用授权说明],s:16pt);v(17pt)
      [河海大学、中国科学技术信息研究所、国家图书馆、中国学术期刊(光盘版)电子杂志社有权保留本人所送交学位论文的复印件或电子文档，可以采用影印、缩印或其他复制手段保存论文。本人电子文档的内容和纸质论文的内容相一致。除在保密期内的保密论文外，允许论文被查阅和借阅。论文全部或部分内容的公布(包括刊登)授权河海大学研究生院办理。]
      v(26pt);align(left,[论文作者(签名)：　　　　　　　　　年　　月　　日]);v(32pt)
    })}
  }
  if paper{back}
  let named-school=[河海大学#if pro{[专业学位]}#degree#[]学位论文]
  let marker-key=label("hhu-part-mark")
  let mk(n)=[#metadata(n)#marker-key]
  let fmt(..nums)={
    let n=nums.pos()
    if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}
  }
  set heading(numbering:fmt)
  show heading:hd=>context{
    let d=hd.level
    let prefix=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.55em)]}
    let words=prefix+hd.body
    let sz=(18pt,16pt,15pt,14pt).at(d - 1,default:12pt)
    let sp=if d<=2{7.5pt}else if d==3{6pt}else{3pt}
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    if d==1{mk(words)}
    block(width:100%,sticky:true,above:sp,below:if d==3{3pt}else{sp},
      align(if d==1{center}else{left},t(words,s:sz,font:he,w:"bold")))
  }
  let sec(title,body,source:none)={next();preserve-heading(source,heading(title,numbering:none));body}
  let marker(n)=place(top+left,{show heading:hide;heading(n,numbering:none,outlined:true);mk(n)})
  let front-blank(p)={
    let tail=query(<hhu-final-front>).last(default:none)
    let start=query(<hhu-main-position>).first(default:none)
    tail!=none and start!=none and tail.location().page() < p and p < start.location().page()
  }
  let hdr(front:false)=context{
    let p=here().page()
    let a=query(marker-key).filter(x=>x.location().page()<=p).last(default:none)
    let n=if a==none{named-school}else if a.location().page()==p or (if front{false}else{calc.odd(counter(page).get().first())}){a.value}else{named-school}
    if not recto-blank(p) and (not front or not front-blank(p)){align(center,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),t(n,s:9pt)))}
  }
  let fol(k)=context if not recto-blank(here().page()) and (k!="I" or not front-blank(here().page())){align(center,t(counter(page).display(k),s:9pt,font:latin-serif))}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let body=nodes(slots.body)
  let chap(c)=c.func()==heading and c.depth==1
  let end-front()={
    [#metadata(none)<hhu-final-front>]
    if paper{
      next()
      page(..sheet,numbering:none,header:none,footer:none,[])
      context counter(page).update(n=>n - 1)
    }else{next()}
  }
  set page(..sheet,numbering:"I",header:hdr(front:true),header-ascent:13pt,footer:fol("I"),footer-descent:15pt)
  counter(page).update(1)
  if "preface" in slots {sec([前　言],slots.preface);end-front()}
  if "abstract" in slots{
    mk([摘要]);ct([摘要]);v(12pt)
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
    if meta.keywords_list.len()>0{v(1fr,weak:true);block({set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
    end-front()
  }
  if "abstract-en" in slots{
    mk([ABSTRACT]);ct([ABSTRACT],font:latin-serif);v(12pt)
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
    if meta.keywords_en_list.len()>0{v(1fr,weak:true);block({set par(first-line-indent:0pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]})}
    end-front()
  }
  if body.any(chap){
    mk([目录]);ct([目录],font:f);v(12pt)
    show outline.entry: it=> {
      set text(font:f,size:12pt,weight:if it.level==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
      link(it.element.location(),it.indented(it.prefix(),[#it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#it.page()]))
    }
    outline(title:none,depth:3,indent:1em);end-front()
  }
  if g("list_figures")==true{mk([插图清单]);ct([插图清单]);outline(title:none,target:figure.where(kind:image));end-front()}
  if g("list_tables")==true{mk([表格清单]);ct([表格清单]);outline(title:none,target:figure.where(kind:table));end-front()}
  if "symbols" in slots{sec([符号和缩略词说明],slots.symbols);end-front()}
  right-start()
  set page(..sheet,numbering:"1",header:hdr(),header-ascent:13pt,footer:fol("1"),footer-descent:15pt)
  counter(page).update(1)
  [#metadata(none)<hhu-main-position>]
  set heading(numbering:fmt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:f)
  show figure.caption:set par(leading:5.1pt,spacing:5.1pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(size:10.5pt,font:f)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table): fg=>context{
    show table: it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(c=>c.func()==table.hline){
        let n=h.children.len()
        let again=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none and fg.numbering!=none{
          let i=numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))
          block(width:100%,inset:(bottom:5pt),ct([表 #i（续） #fg.caption.body],s:10.5pt,font:f,w:"regular"))
        })
        table(columns:(1fr,)*n,table.header(again,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.6pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    fg
  }
  let numbered(items,prefix)={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"."+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))],number-align:right)
    for x in items{x}
  }
  let indexes(xs)=xs.enumerate().filter(((_,e))=>chap(e)).map(((i,_))=>i)
  let sub=indexes(body)
  if sub.len()==0{numbered(body,"1")}else{
    for x in body.slice(0,sub.first()){x}
    for (i,pos) in sub.enumerate(){
      if i>0{if paper and pro and not phd{right-start()}else{next()}}
      numbered(body.slice(pos,sub.at(i+1,default:body.len())),str(i+1))
    }
  }
  let thanks()=if not b and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
  if g("thanks_first")==true{thanks()}
  if slots.bibliography not in (none,[],[ ]) and "bibliography" in slots{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt))}
  if g("thanks_first")!=true{thanks()}
  if "appendix" in slots{
    let app=nodes(slots.appendix)
    let xs=indexes(app)
    if xs.len()==0{sec([附录 A],numbered(app,"A"))}
    else{for (i,pos) in xs.enumerate(){
      let a=numbering("A",i+1)
      let prefix=if i==0{app.slice(0,pos)}else{()};if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};sec([附录 #a　#app.at(pos).body],numbered(prefix+app.slice(pos+1,xs.at(i+1,default:app.len())),a),source:app.at(pos))
    }}
  }
  if "term-index" in slots{sec([索引],slots.at("term-index"))}
  if private("back_pdf")!=""{oni-embed-pdf-pages(private("back_pdf"),pages:(1,))}
}
