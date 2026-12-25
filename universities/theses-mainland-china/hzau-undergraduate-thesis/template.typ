#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let humanities=g("humanities")==true
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let face=zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",binding:left,margin:(inside:32mm,outside:25mm,top:25mm,bottom:25mm))
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,body)
  let new()=pagebreak(weak:true)
  let cen(body,n:12pt,f:face,w:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    text([#body],size:n,font:f,weight:w)
  }))
  let bilingual(a,b)=if b!=""{[#a#linebreak()#b]}else{[#a]}
  let across(a,b)=grid(columns:(1fr,1fr),a,align(right,b))
  let form(rs,rule:false)=grid(columns:(9.5em,1fr),column-gutter:8pt,row-gutter:6pt,align:left+horizon,
    ..rs.map(((lab,x))=>(text(lab,size:11pt,font:sans),block(width:100%,
      stroke:if rule{(bottom:.45pt)}else{none},inset:(bottom:3pt),[#x]))).flatten())
  let classbar=across(if g("class_code")!=""{[分类号 #g("class_code")]}else{[分类号]},
    if g("classification")!=""{[密级 #g("classification")]}else{[密级]})
  let coverfields=(
    ([姓　名：#linebreak()NAME:],bilingual(name,p("author_en"))),
    ([学　号：#linebreak()STUDENT NO.:],p("student_id")),
    ([专　业：#linebreak()MAJOR:],bilingual(p("major"),p("major_en"))),
    ([导　师：#linebreak()SUPERVISOR:],bilingual(p("advisor"),p("advisor_en"))))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:0pt,justify:true)
  if not blind{
    page(paper:"a4",margin:(top:22mm,bottom:20mm,x:32mm),fill:if g("preprinted_cover")==true{white}else{rgb("#68b356")},
      header:none,footer:none,numbering:none,{
      set text(size:10.5pt);set par(first-line-indent:0pt,leading:3pt,justify:false)
      classbar
      v(8mm)
      if g("preprinted_cover")==true{v(73mm)}else{align(center,image("cover-mark.png",width:139mm))}
      v(5mm);cen(meta.title,n:20pt,w:"bold")
      if g("title_en")!=""{v(2mm);cen(g("title_en"),n:16pt,f:latin-serif,w:"bold")}
      v(.7fr)
      form(coverfields,rule:true)
      if p("research")!=""{form((([研究方向：],bilingual(p("research"),p("research_en"))),))}
      if p("finished")!=""{form((([完成时间：],bilingual(p("finished"),p("finished_en"))),))}
      if p("award")!=""{form((([授予日期：],bilingual(p("award"),p("award_en"))),))}
      v(.8fr);cen([中国　武汉#linebreak()WUHAN, CHINA],n:11pt);v(4mm)
      if p("date")!=""{cen(bilingual(p("date"),p("date_en")),n:11pt)}
    })
    leaf({
      classbar;v(18mm)
      cen([华中农业大学学士学位论文],n:21pt,f:sans,w:"bold");v(12mm)
      cen(meta.title,n:20pt,f:sans,w:"bold");v(4mm)
      if g("title_en")!=""{cen(g("title_en"),n:15pt,f:latin-serif,w:"bold")}
      v(1fr)
      align(center,block(width:86%,form((
        ([姓　　　名：],name),([学　　　号：],p("student_id")),
        ..(if humanities{(([专 业 班 级：],p("major_class")),([学 位 类 型：],p("degree_kind")))}
        else{(([专　　　业：],p("major")),([指 导 小 组：],p("supervisor_team")))}),
        ([指 导 教 师：],p("advisor")),([研 究 方 向：],p("research")),
        ..(if humanities{()}else{(([报告提交日期：],p("submit")),([学位授予日期：],p("award")))})))))
      v(1fr)
      if p("department")!=""{cen([华中农业大学#p("department")],n:15pt)}
      cen([中国·武汉],n:13pt);v(9mm)
    })
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:range(1,calc.max(1,calc.floor(meta.at("statement_pages",default:1)))+1))}
    else{leaf({
      set text(size:12pt)
      grid(columns:(6em,1fr),align:center+horizon,
        block(inset:5pt,stroke:.5pt)[学位论文#linebreak()是否保密],block(inset:5pt,stroke:.5pt)[如需保密，解密时间　　　年　月　日])
      v(12mm);cen([独创性声明],n:16pt,f:sans,w:"bold");v(4mm)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得华中农业大学或其他教育机构的学位或证书而使用过的材料，指导教师对此进行了审定。与我一同工作的同志对本研究所做的任何贡献均已在论文中做了明确的说明，并表示了谢意。]
      v(9mm);across([签　名：],[时间：　　年　月　日])
      v(15mm);cen([学位论文使用授权书],n:16pt,f:sans,w:"bold");v(4mm)
      [本人完全了解华中农业大学关于保存、使用学位论文的规定，即学生必须按照学校要求提交学位论文的印刷本和电子版本；学校有权保存提交论文的印刷版和电子版，并提供目录检索和阅览服务，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。本人同意华中农业大学可以用不同方式在不同媒体上发表、传播学位论文的全部或部分内容，为存在馆际合作关系的兄弟高校用户提供文献传递和交换服务，同时本人保留在其他媒体发表论文的权力。]
      [注：保密学位论文（即涉及技术秘密、商业秘密或申请专利等潜在需要提交保密的论文）在解密后适用于本授权书。]
      v(11mm);across([学位论文作者签名：],[导师签名：]);v(6mm);across([签名日期：　　年　月　日],[签名日期：　　年　月　日])
    })}
  }
  let body=slots.body
  let level-one=heading.where(level:1)
  let head-size(l)=(16pt,15pt,14pt,12pt).at(l - 1,default:12pt)
  let region(loc)={
    let a=query(<hzau-abstract>).at(0,default:none)
    let b=query(<hzau-body>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){"1"}else if a!=none and loc.page()>=a.location().page(){"i"}else{"I"}
  }
  let folio(loc)=numbering(region(loc),..counter(page).at(loc))
  let edge-size=if humanities{9pt}else{10.5pt}
  let caption-size=if humanities{12pt}else{10.5pt}
  let cap-weight=if humanities{"bold"}else{"regular"}
  let foot=context cen(folio(here()),n:edge-size,f:latin-serif)
  let running=context{
    let y=g("cohort")
    let h=if calc.odd(here().page()){meta.title}
    else if y==""{[华中农业大学学士学位论文]}else{[华中农业大学#y 届学士学位论文]}
    layout(size=>{
      let row=text(h,font:face,size:edge-size)
      let width=measure(row,width:1000pt).width
      let fit=if width==0pt{1}else{calc.min(1,size.width/width)}
      align(center,scale(x:fit*100%,reflow:true,row))
    })
  }
  set heading(numbering:"1.1.1")
  show heading:it=>{
    set text(font:sans,size:head-size(it.level),weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(left,block(above:8pt,below:6pt,sticky:true,it))
  }
  let head-label(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let kw(label,vals,sep)=if vals.len()>0{
    v(8pt);block({set par(first-line-indent:0pt);strong(label);vals.join(sep)})
  }
  let titles=context{
    for entry in query(heading).filter(x=>x.outlined and x.level<=3){
      let depth=entry.level
      let pre=if entry.numbering==none{[]}else{[#numbering(entry.numbering,..counter(heading).at(entry.location()))#h(1em)]}
      block(above:4pt,link(entry.location(),pad(left:(depth - 1)*2em,
        text(font:sans,size:head-size(depth),[#pre#entry.body #box(width:1fr,repeat[.]) #folio(entry.location())]))))
    }
  }
  set page(..sheet,header:running,header-ascent:if humanities{1.8mm}else{1.3mm},footer:foot,footer-descent:9mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let children=if body.func()==[].func(){body.children}else{(body,)}
  let has-front="abstract" in slots or "abstract-en" in slots or "symbols" in slots
  if has-front or children.any(it=>it.func()==heading){
    counter(page).update(1);head-label([目　录],listed:false);titles;new()
  }
  if has-front{
    counter(page).update(1);[#metadata(none)<hzau-abstract>]
    if "abstract" in slots{head-label([摘　要]);slots.abstract;kw([关键词：],meta.keywords_list,"；")}
    if "abstract-en" in slots{
      if "abstract" in slots{new()}
      set text(font:latin-serif,lang:"en");head-label([Abstract]);slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ")
    }
    if "symbols" in slots{
      if "abstract" in slots or "abstract-en" in slots{new()}
      head-label([缩略语表]);slots.symbols
    }
    new()
  }
  counter(page).update(1);[#metadata(none)<hzau-body>];counter(heading).update(0)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.6em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:caption-size,font:face,weight:cap-weight)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.caption:it=>context{
    let tab=it.position==top
    let list=g(if tab{"tables_en"}else{"figures_en"}).split("|")
    let c=counter(figure.where(kind:if tab{table}else{image})).get().first()
    it
    if list.at(c - 1,default:"")!="" and c>0{
      cen([#(if tab{[Table]}else{[Fig.]}) #c #list.at(c - 1)],n:caption-size,f:latin-serif,w:cap-weight)
    }
  }
  set table(stroke:none,inset:(x:4pt,y:4pt),align:center+horizon)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:3pt)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let row=it.children.at(0,default:none)
      if row!=none and row.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=row.children.len()
        let ct=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){
          let id=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
          if humanities{
            align(right,text(size:10.5pt)[（续表）])
            cen(f.caption,n:caption-size,w:cap-weight)
          }else{cen([续表 #id #f.caption],n:caption-size,w:cap-weight)}
        })
        table(columns:(1fr,)*n,table.header(ct,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:.75pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set footnote(numbering:i=>[#i)])
  show footnote.entry:set text(size:9pt,font:face)
  show bibliography:set text(size:10.5pt,font:face)
  set math.equation(supplement:[式],number-align:right)
  body
  if slots.bibliography!=none{new();head-label([参考文献]);render-bib(slots.bibliography,size:12pt,leading:7pt)}
  if "appendix" in slots{
    new();head-label([附　录]);counter(heading).update(0)
    set heading(numbering:"A.1");slots.appendix
  }
  if not blind and "acknowledgements" in slots{new();head-label([致　谢]);slots.acknowledgements}
  if not blind and g("spine")==true and name!=""{
    let label="华中农业大学学士学位论文　　　"+g("cohort")+"　　　"+name
    leaf(layout(size=>{set par(spacing:0pt);
      let raw=stack(dir:ttb,..label.clusters().map(ch=>box(height:12pt,text(ch,font:sans,size:12pt))))
      let factor=calc.min(1,size.height/measure(raw).height)
      align(center+horizon,scale(y:factor*100%,reflow:true,raw))
    }))
  }
}
