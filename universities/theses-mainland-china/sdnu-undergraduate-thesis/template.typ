#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)={let v=meta.at(k,default:none);if v==none{""}else{str(v)}}
  let yes(k)=meta.at(k,default:false)==true
  let blind=meta.is_blind
  let paper=yes("print_layout")
  let hide(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let names-cn=if names.len()>0{names.join("、")}else{""}
  let song=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let en=latin-serif
  let fang=zh-fangsong
  let margins=(left:25mm,right:20mm,top:25mm,bottom:20mm)
  let sheet=(paper:"a4",margin:margins)
  let new()=pagebreak(weak:true)
  let gap-start=label("sdnu-gap-start")
  let gap-end=label("sdnu-gap-end")
  let blank-here()={
    if not paper or blind{return false}
    let pg=here().page()
    query(gap-start).zip(query(gap-end)).any(((a,b))=>a.location().page() < pg and pg < b.location().page())
  }
  let odd-start()={
    [#metadata(none)#gap-start]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)#gap-end]
    context{
      let prev=query(gap-start).filter(o=>o.location().page() < here().page()).last()
      let skipped=here().page()-prev.location().page()-1
      if skipped>0{counter(page).update(n=>n - skipped)}
    }
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ctr(c,size:16pt,font:hei,weight:"bold",lead:6pt)=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(c,font:font,size:size,weight:weight)
  }))
  let blank=page(..sheet,header:none,footer:none,numbering:none,[])
  let header=if blind{none}else{context if not blank-here(){
    block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),ctr([山东师范大学学士学位论文],size:10.5pt,font:song,weight:"regular"))
  }}
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let under(c)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:1.5pt),align(center,c))
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  set text(font:song,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:13pt,spacing:13pt,justify:true)
  let compact=(str(meta.title).clusters().len()>33 or hide("college").clusters().len()>20 or
    g("major").clusters().len()>25 or hide("advisor").clusters().len()>20)
  leaf({
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    v(3mm)
    if blind{v(22mm)}else{align(center,image("assets/wordmark.jpg",width:77%,height:24mm,fit:"contain"))}
    v(11mm)
    ctr(text([本科生毕业论文],tracking:3.5pt),size:44pt,font:song)
    v(if compact{42mm}else{62mm})
    let fields=(("题　　目：",meta.title),("姓　　名：",names-cn),("学　　号：",hide("student_id")),
      ("专　　业：",g("major")),("指导教师：",hide("advisor")),("学院(部)：",hide("college")))
    set text(font:song,size:16pt)
    align(center,block(width:137mm,grid(columns:(33mm,1fr),column-gutter:0pt,row-gutter:8.5pt,align:left+horizon,
      ..fields.map(((k,item))=>(k,under(text(size:if compact and str(item).clusters().len()>24{14pt}else{16pt},item)))).flatten())))
    v(1fr)
    ctr(if g("date")==""{[　　年　　月　　日]}else{g("date")},size:16pt,font:song,weight:"regular")
    v(19mm)
  })
  if paper and not blind{blank}
  if not blind{
    if g("signed_declaration")!=""{oni-embed-pdf-pages(g("signed_declaration"),pages:(1,))}
    else{leaf({
      v(13mm);ctr([独　创　声　明],font:song);v(24pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6pt)
      par([本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得#box(width:35mm,stroke:(bottom:.5pt),[　])（注：如没有其他需要特别声明的，本栏可空）或其他教育机构的学位或证书使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。])
      v(18pt);grid(columns:(1fr,1fr),[学位论文作者签名：],[导师签字：])
      v(49pt);ctr([学 位 论 文 版 权 使 用 授 权 书],font:song);v(18pt)
      par([本学位论文作者完全了解#underline(strong[学校])有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权#underline(strong[学校])可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。（保密的学位论文在解密后适用本授权书）])
      v(18pt);grid(columns:(1fr,1fr),row-gutter:18pt,
        [学位论文作者签名：],[导师签字：],[签字日期：　　年　月　日],[签字日期：　　年　月　日])
    })}
    if paper{blank}
  }
  let chap=counter("sdnu-chapter")
  let prefix(..ns)={
    let a=ns.pos();let n=a.last()
    if a.len()==1{str(n)}else if a.len()<=3{numbering("1.1",..a)}
    else if a.len()==4{[（#n）]}else{numbering("①",n)}
  }
  let abs-cn=label("sdnu-summary-cn")
  let abs-en=label("sdnu-summary-en")
  let mark(n,c)=[#heading(c,numbering:none)#n]
  set heading(numbering:prefix)
  show heading:it=>context{
    if (if it.has("label"){it.label}else{none}) in (abs-cn,abs-en){box(height:0pt,width:0pt,[])}
    else{
      let d=it.level;let s=(16pt,15pt,14pt,12pt).at(d - 1,default:12pt)
      let num=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}
      set par(first-line-indent:0pt,leading:4pt,justify:false)
      align(if d==1 and (it.numbering==none or not yes("left_chapters")){center}else{left},
        block(sticky:true,above:if d==1{12pt}else{6pt},below:5pt,
          text([#num#it.body],size:s,font:if d<=3{hei}else{song},weight:"bold")))
    }
  }
  show outline.entry:it=>link(it.element.location(),block(spacing:2pt,par(first-line-indent:0pt,leading:4pt,[
    #set text(font:song,size:12pt)
    #h((it.level - 1) * 3em)#it.prefix()#if it.prefix() not in (none,[]){h(.38em)}#it.body()
    #h(.25em)#box(width:1fr,repeat[·])#h(.25em)#it.page()
  ])))
  set page(..sheet,numbering:none,header:header,header-ascent:25%,footer:none)
  v(13mm);ctr([目　录],size:14pt,font:song);v(18pt)
  outline(title:none,depth:3)
  if paper and not blind{odd-start()}else{new()}
  let outpage(f)=context{
    if not blank-here(){
      let n=if paper and not blind{here().page()}else{counter(page).get().first()}
      let al=if calc.odd(n){right}else{left}
      align(al,text(counter(page).display(f),font:en,size:10.5pt))
    }
  }
  set page(..sheet,numbering:"A",header:header,header-ascent:25%,footer:outpage("A"),footer-descent:33%)
  counter(page).update(1)
  if "abstract" in slots{
    mark(abs-cn,[摘要])
    v(18pt)
    ctr(meta.title,size:16pt)
    if not blind{
      if names-cn!=""{v(9pt);ctr(names-cn,font:fang,size:14pt,weight:"regular")}
      v(4pt);ctr([（山东师范大学#hide("college")#g("major")#hide("cohort")）],font:fang,size:10.5pt,weight:"regular")
    }
    v(12pt);par([#strong[摘要：]#slots.abstract])
    if meta.keywords_list.len()>0{v(9pt);par([#strong[关键词：]#meta.keywords_list.join("；")])}
    if g("classification")!=""{v(3pt);text(size:10.5pt,[中图分类号：#g("classification")])}
  }
  if "abstract-en" in slots{
    if yes("split_abstract"){if paper and not blind{odd-start()}else{new()}}else{v(19pt)}
    mark(abs-en,[Abstract])
    ctr(g("title_en"),size:16pt,font:en)
    if not blind{
      if hide("author_en")!=""{v(7pt);ctr(hide("author_en"),size:12pt,font:en,weight:"regular")}
      v(4pt);ctr([(#if hide("college_en")!=""{[#hide("college_en"), ]}Shandong Normal University)],size:12pt,font:en,weight:"regular")
    }
    v(10pt)
    set text(font:en,lang:"en")
    par(first-line-indent:0pt,[#strong[Abstract: ]#slots.at("abstract-en")])
    if meta.keywords_en_list.len()>0{v(7pt);par(first-line-indent:0pt,[#strong[Key words: ]#meta.keywords_en_list.join("; ")])}
  }
  if paper and not blind{odd-start()}else{new()}
  set page(..sheet,numbering:"1",header:header,header-ascent:25%,footer:outpage("1"),footer-descent:33%)
  counter(page).update(1)
  set footnote(numbering:n=>[\[#n\]])
  set footnote.entry(indent:0pt,gap:3pt,separator:line(length:30%,stroke:.45pt))
  show footnote.entry:set text(font:song,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:false)
  let local(n,loc)=numbering("1-1",calc.max(1,chap.at(loc).first()),n)
  let fnum(n)=local(n,here())
  show figure.where(kind:image):set figure(numbering:fnum,supplement:[图])
  show figure.where(kind:table):set figure(numbering:fnum,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let head=it.children.at(0,default:none)
      if head!=none and head.func()==table.header and not it.children.any(x=>x.func()==table.hline or x.func()==table.footer){
        let loc=f.location()
        let row=table.cell(x:0,colspan:it.columns.len(),inset:0pt,context if here().page()>loc.page(){
          let n=local(counter(figure.where(kind:table)).at(loc).first(),loc)
          block(width:100%,inset:(bottom:5pt),align(center,text([表 #n（续）#h(1em)#f.caption.body],font:song,size:10.5pt)))
        })
        table(columns:it.columns,align:center+horizon,inset:(x:5pt,y:4pt),stroke:none,
          table.header(row,table.hline(stroke:1.25pt),..head.children,table.hline(stroke:.75pt)),
          ..it.children.slice(1),table.footer(table.hline(stroke:1.25pt)))
      }else{it}
    }
    f
  }
  show table:set text(font:song,size:10.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right,supplement:none)
  show math.equation.where(block:true):set block(above:7pt,below:7pt)
  for it in kids(slots.body){
    if it.func()==heading and it.depth==1{
      chap.step()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    it
  }
  let section(t,c)={
    new()
    heading(t,numbering:none)
    c
  }
  if slots.bibliography not in (none,[],[ ]){section([参考文献],render-bib({slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries)}},size:10.5pt,leading:6pt,entry-spacing:7pt))}
  if "appendix" in slots{
    section([附录],{
      for it in kids(slots.appendix){
        if it.func()==heading{preserve-heading(it,heading(it.body,level:calc.max(2,it.depth),numbering:none,outlined:false))}else{it}
      }
    })
  }
  if not blind and "acknowledgements" in slots{section([致　谢],text(size:10.5pt,slots.acknowledgements))}
}
