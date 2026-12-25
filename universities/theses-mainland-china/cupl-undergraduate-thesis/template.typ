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
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let private(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let kai=zh-kai
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:20mm,y:25mm))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let new()=pagebreak(weak:true)
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  let label-head(..xs)={
    let p=xs.pos()
    if g("decimal_headings")==true{numbering("1.1",..p)}
    else{numbering(("一、","（一）","1.","（1）","①").at(p.len() - 1,default:"1."),p.at(-1,default:1))}
  }
  let folio-style(loc)={
    let m=query(<cupl-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(folio-style(here())),n:10.5pt,font:latin-serif)
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let circles="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  set footnote(numbering:i=>context {
    let previous=query(footnote)
    let fn=previous.at(i - 1,default:none)
    let n=if fn!=none{previous.slice(0,i).filter(x=>x.location().page()==fn.location().page()).len()}else{1}
    circles.at(n - 1,default:str(n))
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  page(..sheet,header:none,footer:none,numbering:none,{
    align(right,text([论文编号：#private("thesis_number")],font:kai,size:14pt))
    v(.65fr);cen([中国政法大学],n:22pt,font:kai);v(16pt);cen([本科生毕业论文],n:26pt,font:kai)
    v(1fr);cen(meta.title,n:22pt,font:kai)
    if g("subtitle")!=""{v(7pt);cen([——#g("subtitle")],n:14pt,font:kai)}
    v(1fr)
    align(center,{
      set text(font:kai,size:14pt)
      set par(first-line-indent:0pt,leading:4pt,justify:false)
      let rows=(("学　号",private("student_id")),("姓　名",names.join("、")),("学　院",private("college")),
        ("专　业",g("major")),("年　级",g("cohort")),("指导教师",private("advisor")),
        ("成　绩",private("grade")),("完成时间",g("completed")))
      grid(columns:(5em,17em),row-gutter:10pt,column-gutter:5pt,
        ..rows.map(((l,r))=>([#l：],[#r])).flatten())
    })
    v(.55fr)
  })
  let head=cen([中 国 政 法 大 学 本 科 生 毕 业 论 文],n:12pt)
  set page(..sheet,header:head,footer:folio,header-ascent:9mm,footer-descent:7mm,numbering:none)
  counter(page).update(1)
  let abstract-title(t,f)={
    v(24pt);cen(t,n:16pt,font:f,w:"bold");v(24pt)
  }
  let abs-label(t,f)=block(above:18pt,below:18pt,{
    set par(first-line-indent:0pt,justify:false)
    text(t,font:f,size:14pt,weight:"bold")
  })
  let key-label(t,words,f)=if words.len()>0{
    block(above:18pt,below:18pt,{
      set par(first-line-indent:0pt,justify:false)
      [#text(t,font:f,size:14pt,weight:"bold")　#words.join("　　")]
    })
  }
  if "abstract" in slots{
    abstract-title(meta.title,sans)
    abs-label([〖摘要〗],sans);slots.abstract;key-label([〖关键词〗],meta.keywords_list,sans)
    new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    abstract-title(upper(g("title_en")),latin-serif)
    abs-label([〖ABSTRACT〗],latin-serif);slots.at("abstract-en")
    key-label([〖KEYWORDS〗],meta.keywords_en_list,latin-serif)
    new()
  }
  let body=nodes(slots.body)
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(folio-style(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  if body.any(x=>x.func()==heading){
    abstract-title([〖目录〗],sans)
    outline(title:none,depth:3,indent:1em)
    new()
    if g("catalogs")==true{
      if g("combined_catalog")==true{
        abstract-title([插图和附表清单],sans)
        outline(title:none,target:figure.where(kind:image))
        outline(title:none,target:figure.where(kind:table));new()
      }else{
        abstract-title([插图清单],sans);outline(title:none,target:figure.where(kind:image));new()
        abstract-title([附表清单],sans);outline(title:none,target:figure.where(kind:table));new()
      }
    }
  }
  counter(page).update(1)
  [#metadata(none)<cupl-main>]
  set text(size:14pt)
  set par(leading:6pt,spacing:6pt)
  set heading(numbering:label-head)
  show heading:it=>{
    let l=it.level
    set text(font:if l>=4{kai}else{face},size:if l==1{15pt}else{14pt},weight:if l<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:if l==1{0pt}else{6pt},spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>2{8.5mm}else{0pt}),
      above:(24pt,18pt,12pt,6pt).at(l - 1,default:6pt),below:(24pt,18pt,6pt,6pt).at(l - 1,default:6pt),sticky:true,it))
  }
  show quote.where(block:true): it=>block(inset:(left:2em),text(it,font:kai,size:14pt))
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Fig"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,font:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt);v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let is-main-heading(x)=x.func()==heading and x.depth==1
  let roots=body.filter(is-main-heading)
  let passed-intro=false
  for el in body{
    if is-main-heading(el){
      if el.body==[引言] or el.body==[绪论]{
        tagged-h(el,heading([引　　言],numbering:none));passed-intro=true
      }else{
        if passed-intro{new();passed-intro=false}
        if el.body==[结论]{tagged-h(el,heading([结　　论],numbering:none))}else{el}
      }
    }else{el}
  }
  if not blind{
    if "author-signature" in slots{v(2em);align(right,slots.at("author-signature"))}
  }
  if slots.bib_entries.len()>0{
    new();heading([参考文献],numbering:none)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:3pt)
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:5.5pt,entry-spacing:3pt)
    let es=slots.bib_entries
    let groups=if g("category_bib")==true{
      (("著作类",("book",)),("期刊论文类",("article-journal",)),("文集论文类",("chapter","paper-conference")),
        ("学位论文类",("thesis",)),("网址及其他类",()))
    }else{(("",()),)}
    let no=0
    for (group,kinds) in groups{
      let used=groups.map(x=>x.last()).flatten()
      let entries=es.filter(e=>if kinds.len()>0{e.type in kinds}else{e.type not in used})
      if entries.len()>0 and group!=""{no+=1;block(strong([#numbering("一、",no)#group]))}
      for (i,e) in entries.enumerate(){
        let row=par([#sym.bracket.l#(i + 1)#sym.bracket.r #e.body])
        if e.target==none{row}else{[#row#label(e.target)]}
      }
    }
  }else if slots.at("bibliography",default:none) not in (none,[],[ ]){new();heading([参考文献],numbering:none);render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:3pt)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    new()
    heading([附　　录],numbering:none)
    let ap=if xs.any(is-main-heading){xs}else{(heading(depth:1,[]),)+xs}
    let no=0
    for el in ap{
      if is-main-heading(el){
        if no>0{new()}
        no+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          show heading: it=>block(above:18pt,below:18pt,inset:(left:2em),text(it,size:10.5pt))
          let h=heading([附录 #numbering("A",no)　　#el.body],level:2,numbering:none,outlined:false)
          let l=el.at("label",default:none)
          if l==none{h}else{[#h#l]}
        }
      }else{
        let k=calc.max(1,no)
        set figure(numbering:i=>numbering("A1",k,i))
        set math.equation(numbering:i=>[(#numbering("A1",k,i))])
        el
      }
    }
  }
  if not blind and "acknowledgements" in slots{
    new();heading([致　　谢],numbering:none)
    set text(size:10.5pt)
    set par(leading:5.5pt,spacing:3pt)
    slots.acknowledgements
  }
}
