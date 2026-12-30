#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let pro=g("professional")==true
  let degree=if phd{"博士"}else{"硕士"}
  let title=if blind and pro and not phd{"专业硕士学位论文"}else{degree+"学位论文"}
  let face=(..latin-serif,..zh-serif)
  let boldface=(..latin-serif,..zh-sans)
  let dims=(paper:"a4",margin:(left:35mm,right:25mm,top:30mm,bottom:30mm))
  let fmt(c,n:12pt,f:face,w:"regular")=text(c,font:f,size:n,weight:w)
  let centered(c,n:16pt,f:boldface,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,justify:false,leading:5pt);fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(body)=page(..dims,header:none,footer:none,numbering:none,{set par(spacing:0pt);body})
  let pdf(k)=oni-embed-pdf-pages(p(k),pages:(1,))
  let ch(c)=c.func()==heading and c.depth==1
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  let bs=node(slots.body)
  let notation(..n)={
    let z=n.pos()
    if z.len()==1{[第#z.first()章]}else{numbering("1.1",..z)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,first-line-indent:(amount:2em,all:true),spacing:8pt,justify:true)
  set heading(numbering:notation)
  show heading:x=>{
    let d=x.level
    let n=(16pt,14pt,12pt).at(d - 1,default:12pt)
    let head=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(1em)#x.body]}
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if d==1{block(width:100%,sticky:true,above:14pt,below:17pt,centered(head))}
    else{block(sticky:true,above:6pt,below:2pt,fmt(head,n:n,f:boldface,w:"bold"))}
  }
  let sec(t)=heading(t,numbering:none)
  let field(c)=block(width:100%,inset:(bottom:1.5pt),stroke:(bottom:.5pt),centered([#c],n:14pt,f:face,w:"regular"))
  let rows(rr)=grid(columns:(35mm,1fr),row-gutter:7pt,align:left+horizon,..rr.filter(z=>z.at(1)!="").map(((k,v))=>(fmt(k,n:14pt),field(v))).flatten())
  let sign(x,w:22mm)=[#x#h(2mm)#box(width:w,line(length:100%,stroke:.4pt))]
  if p("cover_pdf")!=""{pdf("cover_pdf")}
  else{leaf({
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:4pt,align:(left,right),fmt([分类号：#g("classification")],n:10.5pt),
      fmt([单位代码：10749],n:10.5pt),fmt(if not blind and g("security")!=""{[密　级：#g("security")]},n:10.5pt),[])
    v(16mm);align(center,image("nxu-wordmark.png",width:103mm));v(9mm)
    centered(title,n:24pt,f:face,w:"regular")
    if not blind{v(5pt);centered(if pro{[（专业学位）]}else{[（学术学位）]},n:12pt,f:face,w:"regular")}
    v(8mm);centered(meta.title,n:22pt,f:face)
    v(10mm)
    align(center,block(width:123mm,rows((
      ("姓　　　名：",authors.join("　")),("学　　　号：",if blind{g("review_student_id")}else{g("student_id")}),
      ("指 导 教 师：",p("advisor")),("合 作 导 师：",p("coadvisor")),
      (if pro and not blind{"培 养 单 位："}else{"学　　　院："},g("college")),
      (if pro and not blind{"专 业 领 域："}else{"专　　　业："},g("major")),
      ("研 究 方 向：",g("research_area")),("申 请 学 位：",g("applied_degree"))
    ))))
    if g("date")!=""{v(1fr);centered(g("date"),n:14pt,f:face,w:"regular")}
  })}
  if g("spine")==true and not blind{
    leaf(align(center+horizon,rotate(90deg,block(width:190mm,[
      #fmt([#g("student_id")],f:zh-fangsong)#h(1fr)#fmt(meta.title,f:zh-fangsong)#h(1fr)#fmt(authors.join("　"),f:zh-fangsong)
    ]))))
  }
  if p("english_cover_pdf")!=""{pdf("english_cover_pdf")}
  else if g("title_en")!="" or "abstract-en" in slots{leaf({
    set text(font:latin-serif,lang:"en")
    centered([A Dissertation Submitted to Ningxia University],n:16pt,f:latin-sans)
    centered([for the Degree of #if phd{[Doctor]}else{[Master]}],n:16pt,f:latin-sans);v(27mm)
    centered(g("title_en"),n:18pt,f:latin-sans)
    v(1fr)
    if not blind and p("author_en")!=""{centered([Author: #p("author_en")],n:14pt,f:latin-serif,w:"regular");v(5pt)}
    if not blind and p("advisor_en")!=""{centered([Supervisor: #p("advisor_en")],n:14pt,f:latin-serif,w:"regular");v(5pt)}
    v(13mm)
    if g("college_en")!=""{centered(g("college_en"),n:14pt,f:latin-serif,w:"regular");v(5pt)}
    centered([Ningxia University],n:14pt,f:latin-serif,w:"regular");v(5pt)
    centered([Yinchuan, P.R. China],n:14pt,f:latin-serif,w:"regular")
    if g("date_en")!=""{v(5pt);centered(g("date_en"),n:14pt,f:latin-serif,w:"regular")}
    v(7mm)
  })}
  if p("statement_pdf")!=""{pdf("statement_pdf")}
  else if not blind and ("abstract" in slots or "abstract-en" in slots){leaf({
    centered([学位论文原创性声明]);v(10pt)
    [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究所取得的成果。除文中已经注明引用的内容外，本学位论文不包含其他个人或集体已发表或撰写过的科研成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本声明的法律责任由本人承担。]
    v(9mm);align(center,[#sign([论文作者签名：])　签字日期：　　年　月　日])
    v(16mm);centered([学位论文版权使用授权书]);v(10pt)
    [本学位论文作者和指导教师完全了解宁夏大学有关保留、使用学位论文的规定：学校有权保留并向国家有关部门或机构送交学位论文的复印件和电子版；允许本学位论文被查阅和借阅；学校可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存和汇编本学位论文。]
    v(7pt)
    let b=box(width:9pt,height:9pt,stroke:.5pt)
    grid(columns:(42mm,1fr),row-gutter:5pt,[本学位论文属于：],[保密 #b　　在　　　年解密后适用本授权书],[],[不保密 #b])
    v(13mm)
    grid(columns:(1fr,1fr),column-gutter:4mm,row-gutter:9pt,
      sign([论文作者签名：]),sign([导师签名：]),[签字日期：　　年　月　日],[签字日期：　　年　月　日])
  })}
  let front(t)=heading(t,numbering:none,supplement:[nxu-front])
  show heading.where(supplement:[nxu-front]):x=>box(width:0pt,height:0pt)
  let in-main(l)={
    let v=query(<nxu-body>).at(0,default:none)
    v!=none and l.page()>=v.location().page()
  }
  let empty-front=not ("abstract" in slots or "abstract-en" in slots or bs.any(ch) or g("illustration_lists")==true or g("symbols")!="")
  let header=context{
    let loc=here()
    let prev=query(heading.where(level:1)).filter(x=>x.location().page()<=loc.page()).at(-1,default:none)
    let rt=if prev==none{[]}else if prev.numbering==none{prev.body}else{[
      #numbering("第1章",counter(heading).at(prev.location()).first())#h(.5em)#prev.body
    ]}
    let a=query(<nxu-front-end>).at(0,default:none)
    let b=query(<nxu-body>).at(0,default:none)
    if a==none or b==none or b.location().page()!=loc.page()+1 or (a.location().page()==loc.page() and not empty-front){
    block(width:100%,inset:(bottom:1.2pt),stroke:(bottom:.45pt),{
      set text(font:face,size:10.5pt)
      set par(first-line-indent:0pt,justify:false,leading:3pt)
      grid(columns:(55mm,1fr),column-gutter:4mm,align:(left,right),[宁夏大学#(degree+"学位论文")],rt)
    })}
  }
  let folio(k)=context{
    let pos=here().page()
    let a=query(<nxu-front-end>).at(0,default:none)
    let b=query(<nxu-body>).at(0,default:none)
    if k=="1" or a==none or b==none or b.location().page()!=pos+1 or (a.location().page()==pos and not empty-front){
      centered(counter(page).display(k),n:9pt,f:latin-serif,w:"regular")
    }
  }
  set page(..dims,header:header,header-ascent:5mm,footer:folio("I"),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    front([摘要]);centered([摘　要]);v(10pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong([关键词：])#meta.keywords_list.join("，")]})}
    new()
  }
  if "abstract-en" in slots{
    front([Abstract]);set text(font:latin-serif,lang:"en")
    centered([Abstract],f:latin-serif);v(10pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong([Key words:]) #meta.keywords_en_list.join(", ")]})}
    new()
  }
  let ontoc=it=>{
    let pos=it.element.location()
    link(pos,it.indented(it.prefix(),[
      #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #context numbering(if in-main(pos){"1"}else{"I"},..counter(page).at(pos))
    ]))
  }
  if bs.any(ch){
    heading([目录],numbering:none,supplement:[nxu-front],outlined:false)
    centered([目　录]);v(9pt)
    show outline.entry:ontoc
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.5pt,justify:false)
    outline(title:none,depth:3,indent:2em)
  }
  let lists(k,t)=context if query(figure.where(kind:k)).len()>0{
    new();front(t);centered(t);v(9pt)
    show outline.entry:ontoc
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    outline(title:none,target:figure.where(kind:k))
  }
  if g("illustration_lists")==true{lists(image,[插图清单]);lists(table,[附表清单])}
  if g("symbols")!=""{
    new();front([主要符号表]);centered([主要符号表]);for x in g("symbols").split("\n"){par(x)}
  }
  [#metadata(none)<nxu-front-end>]
  pagebreak(weak:true,to:"odd")
  set page(..dims,header:header,header-ascent:5mm,footer:folio("1"),footer-descent:5mm,numbering:none)
  counter(page).update(1);[#metadata(none)<nxu-body>]
  show quote.where(block:true):q=>block(inset:(left:2em),above:12pt,below:12pt,{set text(font:(..latin-serif,..zh-kai),size:12pt);set par(first-line-indent:(amount:2em,all:true),leading:8pt);q.body})
  set figure(gap:5.5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:boldface,size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,justify:false)
  let by(k)=figure.where(kind:k)
  let read(k,i)=g(k).split("\n").at(i - 1,default:"")
  let series(kind,fg)=query(by(kind)).position(x=>x.location()==fg.location()) + 1
  let caption-no(k,fg)=if fg.numbering!=none{numbering(fg.numbering,..counter(by(k)).at(fg.location()))}
  let notes(k,i)={
    set par(first-line-indent:0pt,leading:3pt)
    if read(k+"_notes",i)!=""{block(above:3pt,fmt([注：#read(k+"_notes",i)],n:7.5pt))}
    if read(k+"_sources",i)!=""{block(above:3pt,fmt([资料来源：#read(k+"_sources",i)],n:7.5pt))}
  }
  show figure.where(kind:image):fg=>context{
    let i=series(image,fg)
    let en=read("figures_en",i)
    show figure.caption:c=>{
      c
      if en!="" and fg.numbering!=none{centered([Figure #caption-no(image,fg)#h(.5em)#en],n:9pt,f:latin-serif)}
    }
    align(center,block(width:88%,fg));notes("figure",i)
  }
  show figure.where(kind:table):fg=>context{
    let i=series(table,fg)
    let en=read("tables_en",i)
    let nu=caption-no(table,fg)
    show figure.caption:c=>{
      c
      if en!="" and fg.numbering!=none{centered([Table #nu#h(.5em)#en],n:9pt,f:latin-serif)}
    }
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          block(inset:(bottom:5pt),{
            centered([表 #nu（续）],n:9pt)
            if en!=""{centered([Table #nu (continued)],n:9pt,f:latin-serif)}
          })
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.3pt),..h.children,table.hline(stroke:.6pt)),
          ..it.children.slice(1),table.hline(stroke:1.3pt))
      }else{it}
    }
    fg;notes("table",i)
  }
  let indexes(x)=x.enumerate().filter(((_,e))=>ch(e)).map(((i,_))=>i)
  let group(s,prefix)={
    for k in (image,table){counter(by(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"-"+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")")
    for x in s{x}
  }
  let i=indexes(bs)
  if i.len()==0{group(bs,"1")}
  else{
    for x in bs.slice(0,i.first()){x}
    for (v,k) in i.enumerate(){if v>0{new()};group(bs.slice(k,i.at(v + 1,default:bs.len())),str(v + 1))}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    let s=node(slots.appendix);let i=indexes(s)
    if i.len()==0{new();sec([附录 A]);group(s,"A")}
    else{
      for (v,k) in i.enumerate(){
        new();let n=numbering("A",v + 1)
        let intro=if v==0{s.slice(0,k)}else{()}

        tagged-h(s.at(k),sec([附录 #n#h(1em)#text(size:0pt)[ ]#s.at(k).body]))
        counter(heading).update((v + 1,0))
        set heading(numbering:(..z)=>numbering("A.1",..z.pos()))
        group(intro+s.slice(k + 1,i.at(v + 1,default:s.len())),n)
      }
    }
  }
  if not blind and "acknowledgements" in slots{new();sec([致　谢]);slots.acknowledgements}
  if not blind and "publications" in slots{new();sec([攻读学位期间发表的相关学术成果]);slots.publications}
}
