#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let social=true
  let blind=meta.is_blind
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=if names.len()==0{""}else{names.join("、")}
  let kind=g("degree")
  let degree=if kind==""{"硕士"}else{kind}
  let title=degree+"学位论文"
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(x:30mm,top:25.4mm,bottom:25.4mm))
  let new()=pagebreak(weak:true)
  let cen(body,n:16pt,f:hei,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text(body,font:f,size:n,weight:w)
  })
  let fields(rows)=align(center,grid(columns:(46mm,86mm),row-gutter:8pt,column-gutter:3pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,size:16pt,font:zh-kai),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),cen(v,n:16pt,f:zh-kai,w:"regular")))).flatten()))
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,body)
  let hnum(..nums)={
    let a=nums.pos();let n=a.last()
    if not social{
      if a.len()==1{[ #n.] }else{numbering("1.1",..a)}
    }else{
      let x=numbering("一",n)
      if a.len()==1{[第#(x)章]}else if a.len()==2{[第#(x)节]}else if a.len()==3{[#x、]}
      else if a.len()==4{[（#x）]}else{numbering("1.1",..a.slice(3))}
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  leaf({
    set par(first-line-indent:0pt)
    let prof=meta.at("professional",default:false)==true
    let tick(on)=box(baseline:1.2pt,square(size:9pt,stroke:.55pt,if on{align(center+horizon,square(size:4pt,fill:black,stroke:none))}else{none}))
    let specialty=[#tick(not prof) 学术学位　#tick(prof) 专业学位]
    v(.5fr);align(center,image("wordmark.png",width:124mm));v(1fr)
    cen(title,n:28pt);v(.7fr)
    cen(meta.title,n:22pt)
    if g("subtitle")!=""{v(5pt);cen(g("subtitle"))}
    v(.8fr)
    fields((("学 科 专 业",g("major")),("学 位 类 型",specialty),
      ..if blind{(("论 文 编 号",g("review_id")),)}
      else{(("研 究 生 姓 名",name),("导师姓名、职称",g("advisor")),("论 文 编 号",g("archive_id")))}))
    v(1fr);cen([湖南师范大学学位评定委员会办公室],n:14pt,f:zh-fangsong,w:"regular")
    if g("date")!=""{v(8pt);cen(g("date"),n:14pt,f:zh-fangsong,w:"regular")}
    v(.45fr)
  })
  leaf({
    set par(first-line-indent:0pt)
    let c=g("classification");let s=g("secrecy")
    {
      set text(font:hei,size:12pt,weight:"bold")
      let fld(k,v)=grid(columns:(35mm,25mm),align:left+horizon,k,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),cen(v,n:12pt)))
      grid(columns:(1fr,1fr),row-gutter:8pt,fld([分 类 号],c),if s==""{[]}else{fld([密　　级],s)},
        fld([学校代码],[10542]),if blind{[]}else{fld([学　　号],g("student_id"))})
    }
    v(1fr);cen(meta.title,n:22pt)
    if g("title_en")!=""{v(8pt);cen(g("title_en"),n:22pt)}
    if g("subtitle")!=""{v(8pt);cen(g("subtitle"))}
    v(.65fr)
    fields((..if blind{(("论 文 编 号",g("review_id")),)}else{(("研 究 生 姓 名",name),("指导教师姓名、职称",g("advisor")))},
      ("学 科 专 业",g("major")),("研 究 方 向",g("research"))))
    v(.9fr);cen([湖南师范大学学位评定委员会办公室],n:14pt,f:zh-fangsong,w:"regular")
    if g("date")!=""{v(8pt);cen(g("date"),n:14pt,f:zh-fangsong,w:"regular")}
    v(.35fr)
  })
  let body=slots.body
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let linked(t,outlined:true)=heading(t,numbering:none,outlined:outlined)
  let front-title(printed,key)={
    show heading:it=>cen(printed)
    linked(key)
  }
  let section(t,c,listed:true)={new();linked(t,outlined:listed);c}
  show heading:it=>{
    let n=it.level
    let size=(16pt,15pt,14pt,14pt).at(n - 1,default:14pt)
    set text(font:if n < 4{hei}else{zh-kai},size:size,weight:if n < 4{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    block(width:100%,above:if n==1{16pt}else{6pt},below:if n==1{16pt}else{5pt},sticky:true,{
      [#metadata(it.location())<hunnu-heading-dst>]
      align(if n==1{center}else{left},it)
    })
  }
  set heading(numbering:hnum)
  if "preface" in slots{leaf({cen([前言]);slots.preface});leaf([])}
  let folio-format(loc)={
    let b=query(<hunnu-body>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){"1"}else{"I"}
  }
  let footer=context {
    let b=query(<hunnu-body>).at(0,default:none)
    let f=query(<hunnu-front>).at(0,default:none)
    let finish=query(<hunnu-front-end>).at(0,default:none)
    let p=here().page()
    if f!=none and p>=f.location().page() and (finish==none or p<=finish.location().page() or b!=none and p>=b.location().page()){
      cen(counter(page).display(folio-format(here())),n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  set page(..sheet,header:none,footer:footer,footer-descent:7mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  counter(page).update(1);metadata(none)
  [#metadata(none)<hunnu-front>]
  let abs(c,en:false,keys:())={
    set text(size:14pt,lang:if en{"en"}else{"zh"})
    front-title(if en{[ABSTRACT]}else{[摘　要]},if en{[英文摘要]}else{[中文摘要]})
    v(16pt);c
    if keys.len()>0{v(9pt);block({
      set par(first-line-indent:0pt)
      text(if en{[Key Words: ]}else{[关键词：]},font:hei,weight:"bold")
      keys.join(if en{", "}else{"，"})
    })}
  }
  if "abstract" in slots{abs(slots.abstract,keys:meta.keywords_list)}
  if "abstract-en" in slots{new();abs(slots.at("abstract-en"),en:true,keys:meta.keywords_en_list)}
  new()
  cen([目　录]);v(12pt)
  show outline.entry:it=>{
    let target=it.element.location()
    let p=it.prefix()
    let n=it.level
    set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
    set text(font:if n==1{hei}else{song},size:14pt,weight:if n==1{"bold"}else{"regular"})
    context {
      let anchor=query(<hunnu-heading-dst>).find(a=>a.value==target)
      let dst=if anchor==none{target}else{anchor.location()}
      link(dst,block(width:100%,inset:(left:(n - 1)*14pt),[
        #if p!=none{[#p#h(.35em)]}#it.body()
        #h(.2em)#box(width:1fr,it.fill)#h(.2em)#numbering(folio-format(dst),..counter(page).at(dst))
      ]))
    }
  }
  outline(title:none,depth:if social{3}else{2})
  [#metadata(none)<hunnu-front-end>]
  pagebreak(to:"odd")
  let header=context {
    let b=query(<hunnu-body>).at(0,default:none)
    let end=query(<hunnu-post>).at(0,default:none)
    let p=here().page()
    if b!=none and p>=b.location().page() and (end==none or p <= end.location().page()){
      cen(if calc.odd(p){meta.title}else{title},n:10.5pt,f:song,w:"regular")
      v(1.5pt);line(length:100%,stroke:1.5pt)
    }
  }
  set page(header:header,header-ascent:7mm)
  counter(page).update(1);[#metadata(none)<hunnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:center+horizon,stroke:.45pt,inset:4pt)
  show table:set text(font:song,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set math.equation(number-align:right,supplement:[式])
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j <= 20{"①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters().at(j - 1)}else{str(j)}
  })
  show footnote.entry:set text(font:zh-fangsong,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(xs,appendix:false)={
    let n=0
    let k=if appendix{xs.position(root)}else{none}
    let prefix=if k!=none and k>0{xs.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for a in (if k!=none{xs.slice(k)}else{xs}){
      if root(a){
        new();reset();n+=1
        if appendix{
          let h=linked(if a.body==[]{[附录]}else{[附录　#a.body]})
          let lbl=a.at("label",default:none)
          if lbl==none{h}else{[#h#lbl]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A-1",1,k));set math.equation(numbering:k=>[（#numbering("A-1",1,k)）]);q}}
        }else{a}
      }else{
        let i=calc.max(1,n)
        set figure(numbering:k=>numbering(if appendix{"A-1"}else{"1-1"},i,k))
        set math.equation(numbering:k=>[（#numbering(if appendix{"A-1"}else{"1-1"},i,k)）])
        a
      }
    }
  }
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }
    }else{linked([引言]); intro-content};new()}
  if "literature-review" in slots{linked([文献综述]);slots.at("literature-review");new()}
  series(nodes(body))
  if "conclusion" in slots{section([结语],slots.conclusion)}
  [#metadata(none)<hunnu-post>]
  if slots.bibliography!=none and slots.bibliography!=[]{
    new()
    linked([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading(depth:1,[]),)+xs},appendix:true)
  }
  if not blind{
    if "publications" in slots{section([攻读学位期间发表的学术论文],slots.publications)}
    if "acknowledgements" in slots{section([后记],slots.acknowledgements)}
    if g("statement_pdf")!=""{new();oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({set par(spacing:0pt);
      cen([湖南师范大学学位论文原创性声明]);v(17pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(12pt);[学位论文作者签名：　　　　　　　年　　　月　　　日]
      v(27pt);cen([湖南师范大学学位论文版权使用授权书]);v(17pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，研究生在校攻读学位期间论文工作的知识产权单位属湖南师范大学。同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权湖南师范大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      v(15pt);[作者签名：　　　　日期：　　　年　　　月　　　日] 
      par([导师签名：　　　　日期：　　　年　　　月　　　日])
    })}
  }
}
