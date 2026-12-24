#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let ug=false
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let a=if blind{()}else{meta.authors.map(x=>x.name)}
  let authors=a.join("、")
  let face=zh-serif
  let en=latin-serif
  let hei=zh-sans
  let legacy=ug and g("legacy_rules")==true
  let phd=not ug and g("doctoral")==true
  let category=if phd{[博士研究生学位论文]}else if g("professional")==true{[专业硕士研究生学位论文]}else{[硕士研究生学位论文]}
  let base=(paper:"a4",margin:if ug{
    if legacy{(left:30mm,right:20mm,top:25mm,bottom:25mm)}else{(inside:30mm,outside:20mm,top:30mm,bottom:27mm)}
  }else{(inside:35mm,outside:25mm,top:30mm,bottom:25mm)})
  let cover-dim=(paper:"a4",margin:(x:26mm,y:23mm))
  let fmt(c,n:16pt,f:face,w:"bold")=text(c,font:f,size:n,weight:w)
  let centered(c,n:16pt,f:face,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,leading:6pt,justify:false);fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..cover-dim,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let one(k)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:(1,))}
  let bar(w)=box(width:w,line(length:100%,stroke:.5pt))
  let field(c)=block(width:100%,inset:(bottom:1.5pt),stroke:(bottom:.5pt),align(center,{
    set par(leading:3pt,first-line-indent:0pt,justify:false);box(height:12pt);c
  }))
  let rowgrid(rows,label:37mm)=grid(columns:(label,1fr),row-gutter:8pt,align:(left+horizon,center+horizon),..rows.map(((k,v))=>(k,field(v))).flatten())
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch1(c)=c.func()==heading and c.depth==1
  let xs=nodes(slots.body)
  let number(..n)={
    let z=n.pos();let i=z.last()
    if g("short_numbering")==true{
      if z.len()==1{[#numbering("一",i)、]}
      else if z.len()==2{[（#numbering("一",i)）]}
      else if z.len()==3{[#i、]}
      else if z.len()==4{[（#i）]}
      else{numbering("1.1",..z)}
    }else if z.len()==1 and not ug{[第 #i 章]}else{numbering("1.1",..z)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:if legacy{3pt}else if ug{10pt}else{6pt},spacing:if legacy{3pt}else if ug{10pt}else{6pt},justify:true)
  set heading(numbering:number)
  show heading:hd=>{
    let d=hd.level
    let n=if legacy{(15pt,14pt,14pt).at(d - 1,default:14pt)}
      else if ug{(16pt,14pt,12pt).at(d - 1,default:12pt)}
      else{(15pt,14pt,12pt).at(d - 1,default:12pt)}
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    let c=fmt(hd,n:n,f:if legacy{face}else{hei})
    if d==1{align(center,block(sticky:true,above:8pt,below:10pt,c))}
    else{block(sticky:true,above:7pt,below:1pt,{if ug and not legacy and d>=3{h(2em)};c})}
  }
  let sec(t)=heading(t,numbering:none)
  let hidden-head(t)=heading(t,numbering:none,supplement:[YNU front outline])
  show heading.where(supplement:[YNU front outline]):h=>box(width:0pt,height:0pt)
  let sig(label)= [#label #bar(24mm)]
  let text-size=if ug and legacy{10.5pt}else{12pt}
  let mainfolio(k)=context{
    let f=counter(page).display(k)
    if ug and k=="1" and not legacy{
      let last=query(<ynu-last>).at(0,default:none)
      let total=if last==none{f}else{numbering("1",..counter(page).at(last.location()))}
      centered([第 #f 页（共 #total 页）],n:10.5pt,w:"regular")
    }else{centered(f,n:if ug{10.5pt}else{9pt},f:en,w:"regular")}
  }
  let in-body(pos)={let k=query(<ynu-body>).at(0,default:none);k!=none and pos.page()>=k.location().page()}
  let mainhead=if (not ug and g("hide_running_header")==true) or legacy{none}else{context{
    let pos=here();let k=query(<ynu-body>).at(0,default:none)
    let h=query(heading.where(level:1)).filter(x=>k!=none and x.location().page()>=k.location().page() and x.location().page()<=pos.page()).at(-1,default:none)
    let cur=if h==none{[]}else{h.body}
    let even=if ug{meta.title}else if phd{[云南大学博士学位论文]}else if g("professional")==true{[云南大学专业硕士学位论文]}else{[云南大学硕士学位论文]}
    let c=if calc.odd(pos.page()){cur}else{even}
    if c!=[]{
      if ug{
        block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1pt),centered(c,n:10.5pt,w:"regular"))
      }else{centered(c,n:10.5pt,w:"regular")}
    }
  }}

  if p("cover_pdf")!=""{one("cover_pdf")}
  else{leaf({
    if ug{
      align(left,image("cover-brand.png",width:118mm));v(18mm)
      align(center,image("cover-wordmark.png",width:114mm));v(9mm)
      centered([本科毕业论文（设计）],n:23pt);v(if legacy{28mm}else{27mm})
      set text(size:14pt)
      align(center,block(width:150mm,rowgrid((("题　　目：",meta.title),("学　　院：",g("college")),("专　　业：",g("major")),
        ("姓　　名：",authors),("学　　号：",p("student_id")),("指导教师（职称）：",p("advisor")+if p("advisor_title")!=""{"（"+p("advisor_title")+"）"}else{""})),label:44mm)))
      v(19mm)
      centered(if p("date")!=""{p("date")}else{[　　年　　月　　日]},n:15pt,w:"regular")
    }else{
      set text(size:10.5pt)
      grid(columns:(1fr,1fr),column-gutter:10mm,row-gutter:7pt,
        [分类号 #g("classification")], [密级 #g("security")], [UDC #g("udc")], [编号 #g("number")])
      v(14mm);align(center,image("cover-wordmark.jpg",width:106mm));v(7mm)
      centered(category,n:28pt,f:hei,w:"regular");v(11mm)
      set text(size:18pt,weight:"bold")
      rowgrid((("题　目",meta.title),("Title",g("title_en"))),label:24mm)
      v(12mm)
      set text(size:14pt,weight:"regular")
      rowgrid((("学院（所、中心）",g("college")),("专业名称",g("major")),("研究方向",g("research_area"))),label:42mm)
      v(6pt)
      grid(columns:(27mm,1fr,18mm,1fr),row-gutter:8pt,column-gutter:3pt,align:left+horizon,
        [研究生姓名],field(authors),[学号],field(if blind{g("review_student_number")}else{g("student_id")}),
        [导师姓名],field(p("advisor")),[职称],field(g("advisor_title")))
      v(13mm);centered(p("date"),n:15pt,w:"regular")
    }
  })}
  if p("statement_pdf")!=""{one("statement_pdf")}
  else if not blind{leaf({
    v(12mm)
    centered(if ug{[毕业论文（设计）独创性声明及使用授权]}else{[论文独创性声明及使用授权]},n:18pt,f:hei)
    v(10mm)
    set text(size:14pt);set par(leading:10pt)
    if ug{
      [本毕业论文（设计）是作者在导师指导下取得的成果。除了文中特别加以标注和致谢的地方外，论文（设计）中不包含其他人已经发表或撰写过的研究成果，不存在剽窃或抄袭行为。与作者一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      parbreak()
      [现就论文（设计）的使用对云南大学授权如下：学校有权保留本论文（设计）（含电子版），也可以采用影印、缩印或其他复制手段保存论文（设计）；学校有权公布论文的全部或部分内容，可以将论文（设计）用于查阅或借阅服务；学校有权向有关机构送交学位论文（设计）用于学术规范审查、社会监督或评奖；学校有权将学位论文（设计）的全部或部分内容录入有关数据库用于检索服务。]
    }else{
      [本论文是作者在导师指导下取得的研究成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，不存在剽窃或抄袭行为。与作者一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      parbreak()
      [现就论文的使用对云南大学授权如下：学校有权保留本论文（含电子版），也可以采用影印、缩印或其他复制手段保存论文；学校有权公布论文的全部或部分内容，可以将论文用于查阅或借阅服务；学校有权向有关机构送交学位论文用于学术规范审查、社会监督或评奖；学校有权将学位论文的全部或部分内容录入有关数据库用于检索服务。]
      parbreak()
      [（内部或保密的论文在解密后应遵循此规定）]
    }
    v(16mm)
    grid(columns:(1fr,1fr,1fr),column-gutter:8pt,fmt(sig(if ug{[作者姓名：]}else{[研究生签名：]}),n:11pt,w:"regular"),
      fmt(sig(if ug{[导师姓名：]}else{[导师签名：]}),n:11pt,w:"regular"),fmt(sig([日期：]),n:11pt,w:"regular"))
  })}
  set page(..base,header:none,footer:mainfolio("I"),footer-descent:if ug{10mm}else{6mm},numbering:none)
  counter(page).update(1)
  let contents()=if xs.any(ch1){
    centered([目　录],n:15pt,f:hei);v(10pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      let ft=if ug and not legacy and it.level==1{hei}else{face}
      link(pos,it.indented(it.prefix(),[
        #set text(font:ft,size:12pt)
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context fmt(numbering(if in-body(pos){"1"}else{"I"},..counter(page).at(pos)),n:12pt,f:en,w:"regular")
      ]))
    }
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    outline(title:none,depth:3,indent:2em)
    new()
  }
  if legacy{contents()}
  if "abstract" in slots{
    let name=if ug{[摘　要]}else{[中文摘要]}
    hidden-head(name);centered(name,n:if ug{16pt}else{15pt},f:hei);v(9pt)
    set text(size:text-size)
    slots.abstract
    if meta.keywords_list.len()>0{v(8pt);par([#fmt([关键词：],f:hei,n:text-size)#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract-en" in slots{
    hidden-head([Abstract])
    set text(font:en,lang:"en",size:text-size)
    centered([Abstract],n:if ug{16pt}else{15pt},f:en);v(9pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(8pt);par([#strong([#if ug{[Key Words:]}else{[Key words:]} ])#meta.keywords_en_list.join("; ")])}
    new()
  }
  if not legacy{contents()}
  new()
  set page(..base,header:mainhead,header-ascent:if ug{9mm}else{9mm},footer:mainfolio("1"),footer-descent:if ug{10mm}else{6mm},numbering:none)
  counter(page).update(1);[#metadata(none)<ynu-body>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:face,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  let extra(key,n)=g(key).split("\n").at(n - 1,default:"")
  let below(k,n)=if extra(k,n)!=""{block(above:2pt,fmt([资料来源：#extra(k,n)],n:9pt,w:"regular"))}
  show figure.where(kind:image):it=>context{
    let i=query(figure.where(kind:image)).position(x=>x.location()==it.location()) + 1
    align(center,block(width:86%,it))
    below("figure_sources",i)
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>context{
    let token=("ynu-table-start",f.location())
    let i=query(figure.where(kind:table)).position(x=>x.location()==f.location()) + 1
    show figure.caption:c=>block(width:100%,sticky:true,{metadata(token);c; if extra("table_units",i)!=""{align(right,fmt([单位：#extra("table_units",i)],n:9pt,w:"regular"))}})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let c=table.cell(colspan:n,inset:0pt,context{let anchor=query(metadata).find(x=>x.value==token);if anchor!=none and here().page()>anchor.location().page() and f.caption!=none and f.numbering!=none{centered([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular");v(4pt)}})
        table(columns:(1fr,)*n,table.header(c,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    };f
    below("table_sources",i)
  }
  set math.equation(supplement:[式],number-align:right)


  let enc(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}
    else if n<=50{str.from-unicode(12941+n)}else{circle(radius:5pt,stroke:.4pt,fmt(str(n),n:6pt,f:en,w:"regular"))}
  let note-id=counter("ynu-tailnote")
  show footnote:n=>{
    if not ug or g("use_footnotes")==true{n}
    else{note-id.step();context{
      let i=note-id.get().first()
      [#metadata((i,n.body))<ynu-note>]
      link(label("ynu-note-"+str(i)),super(enc(i)))
    }}
  }
  set footnote(numbering:enc)
  show footnote.entry:e=>if not ug or g("use_footnotes")==true{e}
  set footnote.entry(separator:if ug and g("use_footnotes")!=true{[]}else{line(length:30%,stroke:.5pt)})
  let tailnotes=context if query(<ynu-note>).len()>0{
    new();sec([注释])
    for q in query(<ynu-note>){
      let (i,b)=q.value
      [#metadata(i)#label("ynu-note-"+str(i))]
      block({set par(first-line-indent:0pt);link(q.location(),enc(i));h(.6em);b})
    }
  }
  set math.equation(numbering:"(1)")
  for x in xs{
    if ch1(x){
      new()
      if x.body in ([结论],[结束语]) and ug{
        let h=heading(x.body,numbering:none)
        let tag=x.at("label",default:none)
        if tag==none{h}else{[#h#tag]}
      }else{x}
    }else{x}
  }
  if ug{tailnotes}
  let app()=if "appendix" in slots{
    let values=nodes(slots.appendix)
    let i=0;let k=values.position(ch1)
    let prefix=if k!=none and k>0{values.slice(0,k)}else{()};let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func();if anchored{anchor}
    if k==none{new();sec([附录])}
    for x in (if k!=none{values.slice(k)}else{values}){
      if ch1(x){
        new();i+=1
        let h=sec([附录 #numbering("A",i)#h(.5em)#x.body])
        let tag=x.at("label",default:none)
        if tag==none{h}else{[#h#tag]}
        counter(heading).update((i,0))
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if i==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:n=>"A-"+str(n));set math.equation(numbering:n=>"（A-"+str(n)+"）");q}}
      }else{
        let a=calc.max(i,1)
        if i>0{
          set heading(numbering:(..n)=>numbering("A.1",..n.pos()))
          let m=n=>numbering("A",a)+"-"+str(n)
          show figure.where(kind:image):set figure(numbering:m)
          show figure.where(kind:table):set figure(numbering:m)
          set math.equation(numbering:n=>"("+m(n)+")")
        }
        x
      }
    }
  }
  let thanks()=if not blind and "acknowledgements" in slots{
    new();sec([致谢]);slots.acknowledgements
  }else if blind and not ug and g("review_acknowledgements")!=""{
    new();sec([致谢]);g("review_acknowledgements")
  }
  if legacy{thanks()}
  if not ug{app()}
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献])
    render-bib(slots.bibliography,size:if ug and not legacy{12pt}else{10.5pt},leading:if ug and not legacy{10pt}else{5.25pt},entry-spacing:0pt)
  }
  if ug{if not legacy{thanks()};app()}
  if not ug{
    if not blind and "publications" in slots{
      new();sec(if phd{[攻读博士学位期间完成的科研成果]}else{[攻读硕士学位期间完成的科研成果]});slots.publications
    }
    thanks()
  }
  [#metadata(none)<ynu-last>]
  if ug and p("back_cover_pdf")!=""{new();one("back_cover_pdf")}
  else if ug and not blind and g("omit_back_cover")!=true{
    new();page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,background:image("back-cover.png",width:100%,height:100%,fit:"contain"),[])
  }
}
