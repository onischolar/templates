#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let ns=if b{()}else{meta.authors.map(x=>x.name)}
  let author=ns.join("、")
  let pro=g("professional")==true
  let hum=g("humanities")==true
  let med=g("medicine")==true
  let phd=g("doctoral")==true
  let lev=if phd{"博士"}else{"硕士"}
  let d1=if pro{[专业学位类别]}else{[一级学科]}
  let d2=if pro{[专业领域]}else{[二级学科]}
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let kai=zh-kai
  let geo=(paper:"a4",margin:(x:32mm,y:25.4mm))
  let new()=pagebreak(weak:true)
  let odd()={ [#metadata(none)<csu-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<csu-after>] }
  let blank(p)=query(<csu-before>).zip(query(<csu-after>)).any(((a,b))=>a.location().page() < p and p < b.location().page())
  let clean(x)=page(..geo,header:none,footer:none,numbering:none,x)
  let pieces(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let c(x,n:12pt,font:face,weight:"regular")=block(width:100%,align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(x,font:font,size:n,weight:weight)
  }))
  let fields(x,bold:false,tight:false)=block(width:100%,inset:(x:if tight{8pt}else{21pt}),{
    set text(size:16pt,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    grid(columns:(if tight{6.7em}else{7.7em},1fr),row-gutter:if tight{5pt}else{10pt},column-gutter:8pt,align:left+horizon,..x.flatten())
  })
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let title-sheet(inner:false,tight:false)={
    if inner{
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(1fr,auto),row-gutter:6pt,
        [中图分类号：#g("classification")],[学校代码：10533],[UDC：#g("udc")],[学位类别：#(if pro{"专业学位"}else{"学术学位"})])
    }else if not b and p("access")!=""{
      align(right,[密级：#p("access")　定密日期：#p("access_date")])
    }
    v(if inner{if tight{18pt}else{48pt}}else{if tight{85pt}else{128pt}})
    c([#(lev)学位论文],n:18pt,font:hei,weight:"bold")
    v(if tight{18pt}else{38pt});c(meta.title,n:22pt,font:hei,weight:"bold")
    if inner and g("subtitle")!=""{v(7pt);c([——#g("subtitle")],n:16pt,font:hei)}
    if g("title_en")!=""{v(12pt);c(g("title_en"),n:18pt,font:latin-serif,weight:"bold")}
    v(if inner{if tight{14pt}else{42pt}}else{if tight{24pt}else{67pt}})
    let majors=((d1,g("discipline")),(d2,g("field")))
    if b{fields(majors,bold:true,tight:tight)}
    else if inner{
      fields((([作者姓名],author),)+majors+(([研究方向],g("direction")),([二级培养单位],p("college")),([指导教师],p("supervisor")))+
        (if p("co_supervisor")==""{()}else{(([副指导教师],p("co_supervisor")),)}),tight:tight)
      v(if tight{8pt}else{18pt});grid(columns:(1fr,1fr),row-gutter:6pt,align:center,
        [论文答辩日期],[答辩委员会主席],p("defense_date"),p("chair"))
      v(if tight{7pt}else{16pt});c([中　南　大　学],n:15pt)
    }else{fields(majors+(([作者姓名],author),([指导教师],p("supervisor"))),bold:true,tight:tight)}
    if not b and p("date")!=""{v(if tight{7pt}else{17pt});c(p("date"),n:15pt)}
  }
  let fit-title(inner:false)=context{
    let regular=title-sheet(inner:inner)
    if measure(regular,width:210mm - 64mm).height>297mm - 50.8mm - 5pt{
      title-sheet(inner:inner,tight:true)
    }else{regular}
  }
  if not b and p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
  else if b{clean(fit-title())}
  else{
    page(..geo,header:none,footer:none,numbering:none,
      background:image(if phd{"cover-doctor.jpg"}else{"cover-master.jpg"},width:210mm,height:297mm),
      text(fill:rgb("#ffe0a2"),fit-title()))
  }
  if not b{
    clean([]);clean(fit-title(inner:true));clean([])
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{clean({
      v(8pt);c([学位论文原创性声明],n:16pt,font:hei,weight:"bold");v(12pt)
      [本人郑重声明，所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了论文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得中南大学或其他教育机构的学位或证书而使用过的材料。与我共同工作的同志对本研究所作的贡献均已在论文中作了明确的说明。]
      parbreak();[申请学位论文与资料若有不实之处，本人承担一切相关责任。]
      v(13pt);align(center,[学位论文作者签名：　　　　日期：　　年　月　日])
      v(26pt);c([学位论文版权使用授权书],n:16pt,font:hei,weight:"bold");v(12pt)
      [本学位论文作者和指导教师完全了解中南大学有关保留、使用学位论文的规定：即学校有权保留并向国家有关部门或机构送交学位论文的复印件和电子版，允许本学位论文被查阅和借阅。本人授权中南大学可以将本学位论文的全部或部分内容编入有关数据库进行检索和公开传播，可以采用复印、缩印或其它手段保存和汇编学位论文。本人同意按《中国优秀博硕士学位论文全文数据库出版章程》规定享受相关权益。本人保证：毕业后以学位论文内容发表的论文作者单位注明中南大学；学位论文电子文档的内容和纸质学位论文的内容相一致。]
      parbreak();[延缓公开论文延缓到期后适用本授权书，涉密论文在解密后适用本授权书。]
      parbreak();[本学位论文属于：（请在以下相应方框内打“√”）]
      parbreak();[□公开]
      parbreak();[□延缓公开，延缓期限（　　年　月　日至　　年　月　日）]
      v(13pt);align(center,[学位论文作者签名：　　　　　指导教师签名：　　　　　])
      v(9pt);align(center,[日期：　　年　月　日　　　　日期：　　年　月　日])
    })}
    clean([])
  }
  let fol(f)=context if not blank(here().page()){c(counter(page).display(f),n:9pt,font:latin-serif)}
  let contents=pieces(slots.body)
  let key(..n)={
    let x=n.pos();let j=x.len();let k=x.at(-1,default:1);let z=numbering("一",k)
    if not hum{numbering("1.1",..x)}
    else if j==1{[第#(z)章]}else if j==2{[第#(z)节]}else if j==3{[#z、]}else{[（#z）]}
  }
  set heading(numbering:key)
  show heading:x=>{
    let l=calc.min(x.level,4)
    let fs=(16pt,14pt,12pt,12pt).at(l - 1)
    let content=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(1em)#x.body]}
    block(width:100%,above:if l==1{18pt}else{10pt},below:if l==1{12pt}else{8pt},sticky:true,{
      set text(font:if l==1{hei}else{face},size:fs,weight:if l==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:20pt - fs,spacing:20pt - fs)
      align(if l==1{center}else{left},content)
    })
  }
  set page(..geo,header:none,footer:fol("I"),footer-descent:7.9mm,numbering:"I")
  counter(page).update(1)
  let absdoc(doc,en:false)={
    let f=if en{latin-serif}else{face}
    let head=if en{latin-serif}else{hei}
    let title=if en{g("title_en")}else{meta.title}
    v(18pt)
    if title!=""{c(title,n:16pt,font:head,weight:"bold");v(12pt)}
    set text(size:14pt,font:f,lang:if en{"en"}else{"zh"})
    set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
    let body=pieces(doc)
    let label=text(if en{[Abstract: ]}else{[摘要：]},font:head,weight:"bold")
    let first=body.position(x=>x.func()==par)
    if first==none{{set par(first-line-indent:0pt);[#label#doc]}}
    else{
      body.slice(0,first).join()
      {set par(first-line-indent:0pt);[#label#body.at(first).body]}
      body.slice(first + 1).join()
    }
    if not en and not hum{
      v(20pt);block({set par(first-line-indent:0pt);context{
        let a=query(figure.where(kind:image)).len();let t=query(figure.where(kind:table)).len()
        let n=slots.at("bib_entries",default:()).len()
        [图 #a 幅，表 #t 个，参考文献 #n 篇]
      }})
    }
    let kws=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kws.len()>0 or g("classification")!=""{
      v(40pt);set par(first-line-indent:0pt)
      if kws.len()>0{[#text(if en{[Keywords: ]}else{[关键词：]},font:head,weight:"bold")#kws.join(if en{"; "}else{"；"})];parbreak()}
      if g("classification")!=""{[#text(if en{[Classification: ]}else{[分类号：]},font:head,weight:"bold")#g("classification")]}
    }
    if hum and not en and g("body_words")!=""{v(10pt);align(right,[正文共#g("body_words")字，参考文献#slots.at("bib_entries",default:()).len()篇])}
  }
  if "abstract" in slots{absdoc(slots.abstract)}
  if "abstract-en" in slots{new();absdoc(slots.at("abstract-en"),en:true)}
  if contents.any(chapter){
    new();v(20pt);heading([目　　录],numbering:none,outlined:false);v(20pt)
    show outline.entry:r=>link(r.element.location(),{
      set text(font:if r.level==1{hei}else{face},size:12pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      let prefix=if not hum and r.level==1 and r.element.numbering!=none{[第 #r.prefix() 章]}else{r.prefix()}
      r.indented(prefix,[#r.body()#h(.2em)#box(width:1fr,repeat[·])#h(.2em)#r.page()])
    })
    outline(title:none,depth:3,indent:1em)
  }
  let front(t,x)={new();v(20pt);heading(t,numbering:none,outlined:false);x}
  if med and "abbreviations" in slots{front([英文缩略词说明],slots.abbreviations)}
  if "symbols" in slots{front([符号说明],slots.symbols)}
  odd()
  let running=context if not blank(here().page()){
    let page-now=here().page()
    let hd=query(heading.where(level:1)).filter(x=>x.location().page()<=page-now).last(default:none)
    let v=if hd==none{[]}else if hd.numbering==none{hd.body}
      else if hum{[#numbering(hd.numbering,..counter(heading).at(hd.location())) #hd.body]}
      else{[第 #numbering("1",..counter(heading).at(hd.location())) 章 #hd.body]}
    text(font:face,size:10.5pt,[中南大学#(lev)学位论文#h(1fr)#v])
  }
  set page(..geo,header:running,header-ascent:10.4mm,footer:fol("1"),footer-descent:7.9mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:3pt)
  show figure.where(kind:image):set block(above:10pt,below:18pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:18pt,below:10pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.where(kind:table):fg=>{
    show table:it=>{
      let headr=it.children.at(0,default:none)
      if headr==none or headr.func()!=table.header or it.children.any(x=>x.func()==table.hline){it}
      else{
        let cont=table.cell(colspan:headr.children.len(),inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          c([表 #numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))（续）],n:10.5pt,font:kai)
        })})
        table(columns:it.columns,align:it.align,inset:it.inset,
          table.header(cont,table.hline(stroke:1.5pt),..headr.children,table.hline(stroke:.75pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }
    };fg
  }
  let render(xs,k,app:false)={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
    let n(i)=numbering(if app{"A-1"}else{"1-1"},k,i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[（#n(i)）],supplement:[式],number-align:right)
    xs.join()
  }
  let starts(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let st=starts(contents)
  if st.len()==0{render(contents,1)}
  else{
    if st.first()>0{render(contents.slice(0,st.first()),1)}
    for (i,k) in st.enumerate(){
      if i>0{new()};render(contents.slice(k,st.at(i+1,default:contents.len())),i+1)
    }
  }
  let sec(t,x)={new();v(20pt);heading(t,numbering:none);v(20pt);x}
  if slots.at("bibliography",default:none) not in (none,[]){
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))
  }
  if med and "review" in slots{sec([综述],slots.review)}
  if "appendix" in slots{
    let xs=pieces(slots.appendix);let st=starts(xs)
    if st.len()==0{sec([附录 A],render(xs,1,app:true))}
    else{
      for (i,j) in st.enumerate(){
        let sub(x)=if chapter(x){labelled-heading(x,heading([附录 #numbering("A",i+1)　　#x.body],numbering:none))}
          else if x.func()==heading{labelled-heading(x,heading(x.body,level:x.depth,outlined:false,numbering:none))}else{x}
        let q=if i==0{0}else{j}
        new();v(20pt);render(xs.slice(q,st.at(i+1,default:xs.len())).map(sub),i+1,app:true)
      }
    }
  }
  let pub=slots.at(if b{"publications-blind"}else{"publications"},default:none)
  if pub!=none{sec([攻读学位期间主要的研究成果],pub)}
  if not b and "acknowledgements" in slots{sec([致　　谢],slots.acknowledgements)}
  if not b and g("spine")==true{
    new();clean({
      let vertical(s)=c(stack(dir:ttb,spacing:2pt,..s.clusters().map(x=>text(x,size:14pt))))
      vertical(lev+"学位论文");v(1fr);vertical("中南大学")
    })
  }
}
