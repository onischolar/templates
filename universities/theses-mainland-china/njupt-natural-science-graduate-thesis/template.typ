#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:20mm,bottom:20mm,left:20mm,right:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let phd=meta.at("doctoral",default:false)==true
  let prof=meta.at("professional",default:false)==true
  let deg=if phd{"博士"}else{"硕士"}
  let human=false
  let dbl=meta.at("double_sided",default:false)==true
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let heading-label=if phd{
    if anonymous{"博士学位论文"}else if prof{"专业博士学位论文"}else{"学术博士学位论文"}
  }else if prof{"专业学位硕士论文"}else if anonymous and human{"硕士学位论文"}else{"学术学位硕士论文"}
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let cn(n)=numbering("一",n)
  let chapter(..xs)={
    let a=xs.pos();let n=a.last();let l=a.len()
    if l==1{[第#cn(n)章#h(1em)]}
    else if not human{[#numbering("1.1",..a)#h(1em)]}
    else if l==2{[第#cn(n)节#h(1em)]}
    else if l==3{[#cn(n)、]}
    else{[（#cn(n)）#h(1em)]}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:3pt);c})
  let back()=if dbl{leaf(box(width:0pt,height:0pt))}
  let blank(loc)=dbl and query(<njupt-end>).any(x=>x.location().page()==loc.page()-1) and query(<njupt-start>).any(x=>x.location().page()==loc.page()+1)
  let on-body(loc)={
    let start=query(<njupt-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let folio=context if not blank(here()){cen(counter(page).display(fmt(here())),n:9pt,font:latin-serif)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let public-deg=g("degree")
  let fs=zh-fangsong
  let rows(xs)=align(center,block(width:72%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    set text(size:14pt,font:fs)
    grid(columns:(7em,1fr),row-gutter:7pt,column-gutter:5pt,align:left+horizon,
      ..xs.map(((k,v))=>(text([#k],weight:"bold"),block(width:100%,inset:(bottom:3pt),
        stroke:(bottom:.5pt),align(center,[#v])))).flatten())
  }))
  leaf({
    if not anonymous{
      align(right,[单位代码： 10293　　　密级： #g("classification")])
      v(9mm);align(center,image("wordmark.jpg",width:115mm))
    }else{v(17mm)}
    v(10mm);cen(text(heading-label,tracking:3pt),n:30pt,font:zh-kai,w:"bold")
    v(1fr)
    rows((("论文题目：",meta.title),))
    v(1.2fr)
    let common=if anonymous{()}else{(("学号",p("student_id")),("姓名",author),("导师",p("advisor")))}
    let degree-rows=if prof and not phd{(("专业学位类别",public-deg),("类型",g("study_type")),("专业（领域）",g("major")))}
      else{(("学科专业",g("major")),("研究方向",g("research")),("申请学位类别",public-deg))}
    rows((..common,..degree-rows,..(if anonymous{()}else{(("论文提交日期",g("date")),)})))
    v(1fr)
  });back()
  if not anonymous or phd{
    leaf({
      v(12mm);cen(g("title_en"),n:22pt,font:latin-serif,w:"bold")
      v(1fr)
      if phd{
        cen([Dissertation Submitted to#linebreak()Nanjing University of Posts and Telecommunications#linebreak()for the Degree of],n:18pt,font:latin-serif)
        v(9pt);cen([DOCTOR OF #upper(g("degree_en"))],n:18pt,font:latin-serif,w:"bold")
      }else{
        cen([Thesis Submitted to Nanjing University of Posts and Telecommunications for the Degree of],n:18pt,font:latin-serif)
        v(9pt);cen([Master of #g("degree_en")],n:18pt,font:latin-serif,w:"bold")
      }
      v(1fr);cen([By],n:16pt,font:latin-serif)
      cen(p("student_en"),n:16pt,font:latin-serif)
      v(7pt);cen([Supervisor: #p("advisor_en")],n:16pt,font:latin-serif)
      v(7pt);cen(g("date_en"),n:16pt,font:latin-serif)
      v(1fr)
    });back()
    if not anonymous and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([南京邮电大学学位论文原创性声明],n:18pt,font:zh-sans,w:"bold");v(16pt)
      [本人声明所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得南京邮电大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      parbreak();[本人学位论文及涉及相关资料若有不实，愿意承担一切相关的法律责任。]
      v(20pt);grid(columns:(1fr,1fr,1fr),[研究生学号：],[研究生签名：],[日期：])
      v(16pt);cen([南京邮电大学学位论文使用授权声明],n:18pt,font:zh-sans,w:"bold");v(16pt)
      [本人承诺所呈交的学位论文不涉及任何国家秘密，本人及导师为本论文的涉密责任并列第一责任人。]
      parbreak();[本人授权南京邮电大学可以保留并向国家有关部门或机构送交论文的复印件和电子文档；允许论文被查阅和借阅；可以将学位论文的全部或部分内容编入有关数据库进行检索；可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文。本文电子文档的内容和纸质论文的内容相一致。论文的公布（包括刊登）授权南京邮电大学研究生院办理。]
      parbreak();[非国家秘密类涉密学位论文在解密后适用本授权书。]
      v(20pt);grid(columns:(1fr,1fr,1fr),[研究生签名：],[导师签名：],[日期：])
    })}
    back()
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:if l<=2{face}else{zh-sans+latin-sans},weight:"bold",size:(18pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=4{2em}else{0pt}),above:if l==1{16pt}else{10pt},below:if l==1{16pt}else{8pt},sticky:true,it))
  }
  let header=context if not blank(here()){
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let hd=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    if hd!=none and not (hd.body in ([摘要],[Abstract],[目录])){
      let hh=if hd.numbering==none{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#hd.body]}
      move(dy:2.8mm,block(width:100%,stack(dir:ttb,spacing:2pt,
        grid(columns:(auto,1fr),text([南京邮电大学#if prof and not phd{[专业学位]}#deg#text("研究生学位论文")],size:10.5pt),align(right,text(hh,size:10.5pt))),
        line(length:100%,stroke:.5pt))))
    }
  }
  let recto()=if dbl{
    [#metadata(none)<njupt-end>];pagebreak(weak:true,to:"odd");[#metadata(none)<njupt-start>]
  }else{pagebreak(weak:true)}
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(16pt)
    block({set par(first-line-indent:2em);text([#tag],font:sans,weight:"bold");x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:5mm,footer:folio,footer-descent:2.5mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{title([摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      title([Abstract],{slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,", ")})
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目录],outline(title:none,depth:3,indent:2em),listed:false)
      if not human and g("catalogs")==true{
        title([插图索引],outline(title:none,target:figure.where(kind:image)),listed:false)
        title([表格索引],outline(title:none,target:figure.where(kind:table)),listed:false)
      }
      if "symbols" in slots{title([专用术语注释表],slots.symbols,listed:true)}
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<njupt-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context{
    let token=("njupt-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and f.numbering!=none{cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,font:face);v(4pt)}
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let k=if appendix{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录#if not human or items.filter(root).len()>1{[#numbering("A",n)]}　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A.1",1,k));set math.equation(numbering:k=>[(#numbering("A.1",1,k))]);q}}
        }else{x}

      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(if appendix{"A.1"}else{"1.1"},i,k))
        show figure.where(kind:image):set figure(supplement:[图])
        show figure.where(kind:table):set figure(supplement:[表])
        set math.equation(numbering:k=>[(#numbering(if appendix{"A.1"}else{"1.1"},i,k))])
        x
      }
    }
  }

  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading(depth:1,[]),)+xs},appendix:true)
  }
  let count-app=if "appendix" in slots{calc.max(1,nodes(slots.appendix).filter(root).len())}else{0}
  if human{
    if "publications" in slots and not anonymous{
      title([攻读#deg#text("学位期间相关成果发表情况")],slots.publications)
    }
    if "author-rank" in slots and anonymous{title([攻读#deg#text("学位期间相关成果发表情况")],slots.at("author-rank"))}
  }else{
    for (k,t) in ((if anonymous{"author-rank"}else{"publications"},[攻读#deg#text("学位期间撰写的论文")]),
      ("patents",[攻读#deg#text("学位期间申请的专利")]),("projects",[攻读#deg#text("学位期间参加的科研项目")])){
      if k in slots and (not anonymous or k=="author-rank"){
        count-app+=1
        title([附录#numbering("A",count-app)　#t],slots.at(k))
      }
    }
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
