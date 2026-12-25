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

  let g(k)=meta.at(k,default:"")
  let doctorate=false
  let professional=g("professional")==true
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let kai=zh-kai
  let sheet=(paper:"a4",margin:(x:27mm,y:25mm))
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
  let fields(labels)=align(center,block(width:82%,grid(columns:(9.5em,1fr),row-gutter:7pt,align:left+horizon,
    ..labels.map(((lab,x))=>(text(lab,font:face,size:14pt),block(width:100%,inset:(bottom:4pt))[#x])).flatten())))
  let children(t)=if t.func()==[].func(){t.children}else{(t,)}
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if blind{
    if doctorate and g("doctoral_summary_pdf")!=""{oni-embed-pdf-pages(g("doctoral_summary_pdf"),pages:range(1,calc.max(1,calc.floor(g("doctoral_summary_pages")))+1))}
    leaf({
      set par(first-line-indent:0pt,justify:false,leading:5pt)
      v(35mm)
      cen(if doctorate{[博士学位论文]}else{[硕士学位论文]},n:32pt,weight:"bold")
      v(19mm);cen(meta.title,n:22pt,weight:"bold")
      v(1fr)
      let labels=(
        ([学院名称：],""),
        (if professional{[专业学位类别：]}else{[专业名称：]},g("review_subject")),
        ..(if professional and not doctorate{(([领　　域：],g("review_field")),)}else{()}),
        ([研究方向：],g("review_research")),
        ([论文编号：],g("review_number")),
      )
      fields(labels)
      v(12mm);cen([中国·广州],n:14pt);v(3mm);cen(g("review_date"),n:14pt,font:face);v(14mm)
    })
  }else{
    leaf({
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      pair([学校代码：10564],[学　号：#p("student_id")])
      pair([分类号：#p("class_code")],[密　级：#p("confidential")])
      v(12mm);align(center,image("school-mark.png",width:138mm))
      v(1fr)
      cen(meta.title,n:22pt,weight:"bold")
      v(17mm)
      cen(authors.join("、"),n:16pt,weight:"bold")
      v(1fr)
      let labels=(
        (if professional{[第一指导教师：]}else{[指导教师：]},p("advisor")),
        ..(if professional{(([第二指导教师：],p("second_advisor")),)}else{()}),
        ([学院名称：],p("college")),
        (if professional{[专业学位类别：]}else{[专业名称：]},p("major")),
        ..(if professional and not doctorate{(([领　　域：],p("field")),)}else{()}),
        ([答辩委员会主席：],p("chair")),
      )
      fields(labels)
      v(1fr);cen([中国·广州],n:14pt);v(3mm);cen(p("date"),n:14pt,font:face);v(11mm)
    })
    if p("statement_pdf")!=""{insert("statement_pdf","statement_pages")}
    else{leaf({
      v(13mm)
      cen([华南农业大学],n:16pt,weight:"bold")
      cen([学位论文原创性声明],n:15pt,weight:"bold");v(8mm)
      [本人郑重声明：所呈交的学位论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(8mm);note(pair([作者签名：],[日期：]))
      v(10mm);cen([学位论文版权使用授权书],n:15pt,weight:"bold");v(7mm)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属华南农业大学。学校有权保存并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅或在校园网上发布并供校内师生和与学校有共享协议的单位浏览（除在保密期内的涉密论文外）；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。本人电子文档的内容和纸质论文的内容相一致。]
      v(7mm);note(pair([作者签名：],[日期：]));v(4mm);note(pair([导师签名：],[日期：]))
      v(10mm);cen([学位论文提交同意书],n:15pt,weight:"bold");v(6mm)
      [本学位论文符合国家和华南农业大学关于研究生学位论文的相关规定，达到学位授予要求，同意提交。]
      v(6mm);note(pair([导师签名：],[日期：]));v(4mm);note(pair([学科带头人签名：],[日期：]))
    })}
  }
  let folio(loc)={
    let m=query(<scau-body>).at(0,default:none)
    let scheme=if m==none or loc.page() < m.location().page(){"I"}else{"1"}
    numbering(scheme,..counter(page).at(loc))
  }
  let scheme(..vals)={
    let n=vals.pos()
    if doctorate and n.len()==1{[第 #n.first() 章]}else{numbering("1.1.1.1",..n)}
  }
  set heading(numbering:scheme)
  show heading:it=>context{
    let n=(15pt,14pt,12pt).at(it.level - 1,default:12pt)
    set par(first-line-indent:0pt,justify:false,spacing:n/2,leading:n/2)
    let f=black
    if it.numbering==none{cen(it.body,n:15pt)}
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
  set page(..sheet,header:none,footer:context cen(folio(here()),n:10.5pt,font:latin-serif),footer-descent:5.5mm,numbering:none)
  counter(page).update(1)
  if abstract!=none{title([摘　　　　要]);abstract;kw(text([关键词：],font:black),meta.keywords_list,"；");new()}
  if abstract-en!=none{
    set text(font:latin-serif,lang:"en")
    if g("title_en")!=""{cen(g("title_en"),n:15pt,font:latin-serif,weight:"bold")}
    if not blind{
      let author-en=p("author_en")
      if author-en!=""{cen(author-en,n:12pt,font:latin-serif)}
      let unit=p("affiliation_en")
      if unit!=""{cen([(#unit)],n:12pt,font:latin-serif)}
    }
    [#text([Abstract: ],size:14pt,weight:"bold")#abstract-en]
    kw(text([Key words: ],size:14pt),meta.keywords_en_list,"; ");new()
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
    title([英文缩略词或符号表]);{show table:set align(left);symbols};new()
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
  let chapter(loc)=query(heading.where(level:1)).filter(x=>x.numbering!=none and x.location().page()<=loc.page() and x.location().position().y<=loc.position().y or x.numbering!=none and x.location().page() < loc.page()).len()
  set math.equation(numbering:n=>[（#calc.max(1,chapter(here()))#text(".")#n）],number-align:right)
  show heading.where(level:1):it=>{
    if it.numbering!=none{
      if doctorate{new()}
      counter(math.equation).update(0)
    }
    it
  }
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:1pt,spacing:0pt)
  let long-table(f)={
    show table:it=>{
      let row=it.children.at(0,default:none)
      if row!=none and row.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=row.children.len()
        let continued=table.cell(colspan:n,inset:0pt,context if here().page() > f.location().page(){
          block(width:100%,inset:(bottom:5pt),cen([表 #counter(figure.where(kind:table)).at(f.location()).first()#h(1em)#f.caption.body（续表）],n:10.5pt,font:face))
        })
        table(columns:it.columns,table.header(continued,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show figure.where(kind:table):f=>{
    if f.caption==none or f.body.func()!=[].func(){long-table(f)}
    else{
      let extra=f.body.children.last()
      let before(it)=[
        #it
        #{
          show block.where(above:.35em):k=>if k.body.func()!=align{k.body}
          extra
        }
      ]
      show block.where(above:.35em):k=>if k.body.func()==align{k.body}
      if doctorate{show figure.caption.where(position:top):before;long-table(f)}
      else{long-table(f)}
    }
  }
  show figure.where(kind:image):f=>{
    if doctorate{f}else{
      show block.where(above:.35em):k=>if k.body.func()==align{k.body}
      f
    }
  }
  set footnote(numbering:n=>context{
    let entries=query(footnote)
    let it=entries.at(n - 1,default:none)
    let local=if it==none{n}else{entries.slice(0,calc.min(n,entries.len())).filter(x=>x.location().page()==it.location().page()).len()}
    [(#local)]
  })
  show footnote.entry:set text(font:kai,size:10.5pt)
  slots.body
  if slots.bibliography!=none{
    new();title([参考文献],listed:true)
    render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  if "appendix" in slots{
    let app=children(slots.appendix)
    let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
    let k=app.position(root)
    let split=k!=none
    let app=if split and k>0{
      let pre=app.slice(0,k)

      (app.at(k),)+pre+app.slice(k+1)
    }else{app}
    let idx=0
    if not split{
      idx+=1;new();[#metadata(none)<scau-app>];title([附录 A],listed:true)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    }
    for x in app{
      if root(x){
        idx+=1;new();[#metadata(none)<scau-app>]
        rehead(x,[附录 #numbering("A",idx)#h(1em)#x.body])
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      }else{x}
    }
  }
  if not blind and "publications" in slots{
    new();title([攻读学位期间的研究成果、参研项目和获奖情况],listed:true);slots.publications
  }
  if not blind and "acknowledgements" in slots{new();title([致　　　　谢],listed:true);slots.acknowledgements}
  if not blind and g("spine")==true{
    page(paper:"a4",margin:(y:20mm,x:27mm),header:none,footer:none,numbering:none,layout(size=>{
      let letters=t=>stack(dir:ttb,..t.clusters().map(ch=>box(height:15pt,text(ch,size:14pt,font:black))))
      let labels=letters(meta.title+"　　　"+authors.join("、"))
      let digits="〇一二三四五六七八九".clusters()
      let date=p("date")
      let year=if date==""{""}else{date.split("年").first().clusters().map(ch=>{
        let i="0123456789".clusters().position(x=>x==ch)
        if i==none{ch}else{digits.at(i)}
      }).join("")+"年"}
      let bottom=letters("华南农业大学"+if year!=""{"　　　"+year}else{""})
      let room=size.height - measure(bottom).height - 16pt
      let ratio=calc.min(1,room/measure(labels).height)
      align(center,scale(y:ratio*100%,reflow:true,labels))
      v(1fr)
      align(center,bottom)
    }))
  }
}
