#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let prof=g("professional")==true
  let school="南京信息工程大学"
  let kind=(if phd{"博士"}else{"硕士"})+"学位论文"
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:25mm)
  let inner=(paper:"a4",margin:(top:21mm,bottom:25mm,x:25mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  let folio-style(loc)={
    let m=query(<nuist-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(folio-style(here())),n:10.5pt,font:latin-serif)
  let leaf(c)=page(..cover-sheet,numbering:none,header:none,footer:none,{set par(spacing:0pt);c})
  let fields(rows,n:14pt,f:face,gap:7pt,label-width:7)={
    set text(font:f,size:n)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(label-width*n,1fr),row-gutter:gap,column-gutter:3pt,
      ..rows.map(((a,b))=>([#a：],[#b])).flatten())
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let jacket()={
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:12pt,
      [分类号：#g("class_code")],align(right,[单位代码：10300]),[密　级：#g("access")],align(right,[学　号：#private("student_id")]))
    v(1fr)
    cen((if prof{"专业"}else{"学术"}+"学位"+kind).clusters().join(" "),n:26pt,w:"bold")
    v(.75fr)
    fields((("论文题目",[#meta.title#if g("subtitle")!=""{[#linebreak()——#g("subtitle")]}]),("申请人姓名",names.join("、")),
      ("指 导 教 师",[#private("advisor")#if private("supervisor_external")!=""{[、#private("supervisor_external")]}]),
      (if prof{"类 别 名 称"}else{"学 科 名 称"},g("major")),(if prof{"领 域 名 称"}else{"研 究 方 向"},g("research")),
      ("培 养 学 院",private("college")),("提 交 时 间",private("submit"))),n:15pt)
    v(1fr);cen(g("date"),n:14pt);v(.2fr)
  }
  if phd and not blind and g("spine")==true{
    page(width:430mm,height:297mm,margin:0pt,header:none,footer:none,numbering:none,{
      grid(columns:(210mm,10mm,210mm),rows:(297mm,),[],
        block(height:297mm,inset:(top:50mm,bottom:50mm),stroke:(left:.2pt,right:.2pt),{
          let pieces=meta.title.clusters()
          let authors=names.join("、").clusters()
          let size=calc.min(15,520 / calc.max(1,pieces.len()+authors.len()))*1pt
          grid(rows:(auto,1fr,auto),columns:(1fr,),align:center,
            stack(dir:ttb,..pieces.map(x=>text(x,font:zh-fangsong,size:size))),
            [],stack(dir:ttb,..authors.map(x=>text(x,font:zh-fangsong,size:size))))
        }),
        block(width:210mm,height:297mm,inset:25mm,jacket()))
    })
  }else{leaf(jacket())}
  leaf({
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    align(right,[University code:　10300#linebreak()Student ID:　#private("student_id")])
    v(1fr)
    cen((if prof{"Professional "}else{"Academic "})+(if phd{"Doctoral Dissertation"}else{"Master’s Thesis"}),n:25pt,font:latin-serif,w:"bold")
    v(.9fr)
    fields((("Title",g("title_en")),("Candidate",private("author_en")),("Supervisor",private("advisor_en")),
      (if prof{"Program"}else{"Discipline"},g("major_en")),(if prof{"Specialization"}else{"Research Area"},g("research_en")),
      ("Department/School",private("college_en")),("Submission Date",private("submit_en"))),n:14pt,f:latin-serif,label-width:9)
    v(1fr);cen(g("date_en"),n:14pt,font:latin-serif)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([原创性声明],n:18pt,w:"bold");v(16pt)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。本论文尽我所知，除了文中特别加以标注和致谢的内容外，不包含其他人或其他机构已经发表或撰写过的研究成果，也不包含为获得南京信息工程大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的贡献均已在论文中作了声明并表示谢意。]
      [本人学位论文及涉及相关资料若有不实，愿意承担一切相关的法律责任。]
      v(15pt);[学位论文作者签名：　　　　　　　签字日期：]
      v(25pt);cen([关于论文使用授权说明],n:18pt,w:"bold");v(16pt)
      [本人授权南京信息工程大学可以保留并向国家有关部门或机构送交论文的复印件和电子文档；允许论文被查阅和借阅；可以将学位论文的全部或部分内容编入有关数据库进行检索；可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文。本文电子文档的内容和纸质论文的内容相一致。论文的公布（包括刊登）授权南京信息工程大学研究生院办理。]
      [非国家秘密类涉密学位论文在解密后适用本授权书。]
      v(8pt);[□公开　□保密（　　年　　月）（保密的学位论文在解密后应遵守此协议）]
      v(16pt);[学位论文作者签名：　　　　　　　　签字日期：]
      v(7pt);[指导教师签名：　　　　　　　　　　签字日期：]
    })}
  }
  let ch(..xs)={
    let p=xs.pos()
    if g("social")==true{numbering(("一","（一）","1","（1）").at(p.len() - 1,default:"1"),p.at(-1,default:1))}
    else if p.len()==1{[第#numbering("一",p.first())章]}
    else{numbering("1.1",..p)}
  }
  set heading(numbering:ch)
  show heading:it=>{
    let l=it.level
    set text(font:face,size:(15pt,14pt,12pt,12pt).at(l - 1,default:12pt),weight:if l<=3{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:12pt,below:8pt,sticky:true,it))
  }
  let sec(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x,sep)=if x.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#text(t,font:sans,weight:"bold")#x.join(sep)]})}
  let body=nodes(slots.body)
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(folio-style(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,header:none,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    show heading:it=>cen(it,n:18pt,font:sans,w:"bold")
    sec([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")},listed:false)
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    show heading:it=>cen(it,n:18pt,font:latin-serif,w:"bold")
    sec([Abstract],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")},listed:false)
  }
  if body.any(root){
    sec([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    if g("catalogs")==true{
      sec([图清单],outline(title:none,target:figure.where(kind:image)),listed:false)
      sec([表清单],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  if "symbols" in slots{sec([主要符号表],slots.symbols,listed:false)}
  let run-header=context{
    set par(spacing:0pt)
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    let f=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]}
    cen(if calc.rem(counter(page).get().first(),2)==0{school+kind}else{f},n:9pt)
    v(3pt);line(length:100%,stroke:1.5pt)
  }
  new()
  set page(..inner,header:run-header,header-ascent:8mm,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<nuist-main>]
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context{
    let token=("nuist-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and f.caption!=none and f.numbering!=none{cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular");v(4pt)}
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(xs,app:false)={
    let n=0
    let k=if app{xs.position(root)}else{none}
    let prefix=if k!=none and k>0{xs.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{xs.slice(k)}else{xs}){
      if root(x){
        new();reset();n+=1
        if app{
          counter(heading).update(n - 1)
          let h=if x.body==[]{heading([附录 #numbering("A",n)],numbering:none)}else{heading(x.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节])}
          let l=x.at("label",default:none)
          if l==none{h}else{[#h#l]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:i=>numbering("A-1",1,i));set math.equation(numbering:i=>[（#numbering("A-1",1,i)）]);q}}
        }else{x}
      }else{
        let k=calc.max(n,1)
        let prefix=if app{numbering("A",k)}else{str(k)}
        
        set figure(numbering:i=>[#prefix#[-]#i])
        set math.equation(numbering:i=>[（#prefix#[-]#i）])
        if app{set heading(numbering:"A.1",supplement:[节]);x}else{x}
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec([参考文献],render-bib(slots.bibliography,size:12pt,entry-spacing:0pt,leading:6pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading(depth:1,[]),)+xs},app:true)
  }
  if "index" in slots{sec([索　引],slots.index)}
  if "publications" in slots or "achievements-blind" in slots{
    sec([攻读#(if phd{"博士"}else{"硕士"})学位期间取得的研究成果],if blind{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
}
