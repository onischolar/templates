#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let kai=zh-kai
  let sheet=(paper:"a4",margin:(left:29mm,right:24mm,top:24mm,bottom:24mm))
  let leaf(data)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);data})
  let new()=pagebreak(weak:true)
  let cen(t,n:14pt,font:black,weight:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    text(t,font:font,size:n,weight:weight)
  }))
  let title(t,listed:false)={
    heading(t,numbering:none,outlined:listed)
  }
  let note(t)=align(left,block({set par(first-line-indent:0pt);t}))
  let pair(a,b)=grid(columns:(1fr,1fr),column-gutter:1em,a,b)
  let insert(key,count)=oni-embed-pdf-pages(p(key),pages:range(1,calc.max(1,calc.floor(g(count)))+1))
  let children(t)=if t.func()==[].func(){t.children}else{(t,)}
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind{
    leaf({
      set par(first-line-indent:0pt,leading:6pt,justify:false)
      v(10mm)
      align(center,image("school-mark.png",width:120mm))
      v(12mm)
      cen([本科毕业论文(或设计)],n:36pt,font:face,weight:"bold")
      v(14mm);cen(meta.title,n:22pt,weight:"bold")
      v(1fr)
      let labels=(
        ([学　院：],p("college")),([专　业：],p("major")),
        ([姓　名：],authors.join("、")),([学　号：],p("student_id")),
        ([指导教师：],pair([#p("advisor")],[职称：#p("advisor_title")])),
        ([提交日期：],if p("date")==""{[　　年　月　日]}else{p("date")}),
      )
      align(center,block(width:82%,grid(columns:(5.8em,1fr),row-gutter:8pt,column-gutter:4pt,align:left+horizon,
        ..labels.map(((lab,x))=>(text(lab,font:black,size:15pt),block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt))[#x])).flatten())))
      v(13mm)
    })
    if p("statement_pdf")!=""{insert("statement_pdf","statement_pages")}
    else{leaf({
      v(12mm)
      cen([华南农业大学本科毕业论文（设计）原创性声明],n:14pt,weight:"bold");v(10mm)
      [本人郑重声明：所呈交的毕业论文（设计），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(11mm);note(pair([作者签名：],[日期：　　年　月　日]))
      v(20mm);cen([华南农业大学本科毕业论文（设计）使用授权声明],n:14pt,weight:"bold");v(10mm)
      [本人完全了解学校有关保留、使用毕业论文（设计）的规定，同意学校保留并向国家有关部门或机构送交毕业论文（设计）的复印件和电子版，允许毕业论文（设计）被查阅和借阅。学校可以将本毕业论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编毕业论文（设计）。]
      v(10mm);note(pair([作者签名：],[指导教师签名：]))
      v(4mm);note(pair([日期：　　年　月　日],[日期：　　年　月　日]))
    })}
  }
  let folio(loc)={
    let m=query(<scau-body>).at(0,default:none)
    let scheme=if m==none or loc.page() < m.location().page(){"I"}else{"1"}
    numbering(scheme,..counter(page).at(loc))
  }
  let decimal(..nums)=numbering("1.1.1.1",..nums.pos())
  let chinese(..nums)={
    let n=nums.pos()
    let f=("一","（一）","1.","（1）").at(n.len()-1,default:"1")
    numbering(f,n.last())
  }
  let scheme=if g("humanities")==true{chinese}else{decimal}
  set heading(numbering:scheme)
  show heading:it=>context{
    let n=if it.level==1{14pt}else{12pt}
    set par(first-line-indent:0pt,justify:false,spacing:n/2,leading:n/2)
    let f=if it.level <= 2{black}else{kai}
    if it.numbering==none{cen(it.body)}
    else{
      let label=numbering(it.numbering,..counter(heading).at(it.location()))
      align(left,block(sticky:true,above:6pt,below:6pt,text(font:f,size:n,[#label#h(1em)#it.body])))
    }
  }
  let toc=context{
    for item in query(heading).filter(x=>x.outlined and x.level <= 3){
      let pre=if item.numbering==none{[]}else{[#numbering(item.numbering,..counter(heading).at(item.location()))#h(1em)]}
      block(above:6pt,link(item.location(),[#pre#item.body #box(width:1fr,repeat[.]) #folio(item.location())]))
    }
  }
  let kw(l,vs,s)=if vs.len() > 0{note([#strong(l)#vs.join(s)])}
  let symbols=slots.at("symbols",default:none)
  let abstract=slots.at("abstract",default:none)
  let abstract-en=slots.at("abstract-en",default:none)
  let full=abstract!=none or abstract-en!=none or symbols!=none
  set page(..sheet,header:none,footer:context move(dx:-2.5mm,cen(folio(here()),n:10.5pt,font:latin-serif)),footer-descent:5.5mm,numbering:none)
  counter(page).update(1)
  if abstract!=none{title([摘　　　　要]);abstract;kw(text([关键词：],font:black),meta.keywords_list,"；");new()}
  if abstract-en!=none{
    set text(font:latin-serif,lang:"en")
    if g("title_en")!=""{cen(g("title_en"),n:14pt,font:latin-serif,weight:"bold")}
    if not blind{
      let author-en=p("author_en")
      if author-en!=""{cen(author-en,n:12pt,font:latin-serif)}
      let unit=p("affiliation_en")
      if unit!=""{cen([(#unit)],n:12pt,font:latin-serif)}
    }
    [#strong([Abstract: ])#abstract-en]
    kw([Key words: ],meta.keywords_en_list,"; ");new()
  }
  let table-format(it)={
    let row=it.children.at(0,default:none)
    if row!=none and row.func()==table.header and not it.children.any(k=>k.func()==table.hline){
      table(columns:it.columns,table.header(table.hline(stroke:1.5pt),..row.children,table.hline(stroke:1pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
    }else{it}
  }
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  if symbols!=none{
    show table:table-format
    show table:set align(center)
    title([英文缩略词（符号表）]);symbols;new()
  }
  if full or children(slots.body).any(it=>it.func()==heading){
    title([目　　　　录]);{set par(first-line-indent:0pt);toc};new()
  }
  counter(page).update(1);[#metadata(none)<scau-body>];counter(heading).update(0)
  let group(loc)=query(<scau-app>).filter(it=>it.location().page() <= loc.page()).len()
  let fid(n)={
    let x=group(here())
    if x > 0{[#numbering("A",x)#n]}else{[#n]}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:fid)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fid)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  set figure(gap:4pt)
  set math.equation(numbering:n=>[（式 #fid(n)）],number-align:right)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:1pt,spacing:0pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let row=it.children.at(0,default:none)
      if row!=none and row.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=row.children.len()
        let continued=table.cell(colspan:n,inset:0pt,context if here().page() > f.location().page(){
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #counter(figure.where(kind:table)).at(f.location()).first()#h(1em)#f.caption.body（续表）],n:10.5pt,font:face))
        })
        table(columns:it.columns,table.header(continued,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show footnote.entry:set text(font:face,size:9pt)
  slots.body
  if slots.bibliography!=none{
    new();title([参　考　文　献],listed:true)
    render-bib(slots.bibliography,size:12pt,leading:6pt,hanging-indent:2em)
  }
  if "appendix" in slots{
    let app=children(slots.appendix)
    let root(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
    let first=app.position(root)
    let split=first!=none
    let idx=0
    if not split{
      idx+=1;new();[#metadata(none)<scau-app>];title([附录 A],listed:true)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    }
    for (i,x) in app.enumerate(){
      if first!=none and i < first{continue}
      if root(x){
        idx+=1;new();[#metadata(none)<scau-app>]
        let prefix=if i==first{app.slice(0,i)}else{()}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        keep-label(x,title([附录 #numbering("A",idx)#h(1em)#text(size:0pt)[ ]#x.body],listed:true))
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        prefix.join()
      }else{x}
    }
  }
  if not blind and "acknowledgements" in slots{new();title([致　　　　谢],listed:true);slots.acknowledgements}
  if p("assessment_pdf")!=""{insert("assessment_pdf","assessment_pages")}
}
