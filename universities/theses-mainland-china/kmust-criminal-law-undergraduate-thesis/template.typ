#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:(left:25mm,right:20mm,top:30mm,bottom:25mm))
  let head=if g("cohort")==""{[昆明理工大学本科生毕业论文]}else{[昆明理工大学 #g("cohort") 届本科生毕业论文]}
  let cen(x,n:18pt,f:face,w:"bold",style:"normal")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    text(x,font:f,size:n,weight:w,style:style)
  }))
  let edge=cen(head,n:9pt,w:"regular")
  let leaf(x,cover:true)=page(..sheet,header:if cover{none}else{edge},header-ascent:4mm,footer:none,numbering:none,x)
  let new()=pagebreak(weak:true)
  let kids(x)=if x.func()==[].func(){x.children}else{(x,)}
  let label(x)=block({set par(first-line-indent:0pt);x})
  let data(x)=grid(columns:(5em,1fr),row-gutter:8pt,column-gutter:6pt,align:left+horizon,
    ..x.map(((a,b))=>(a,block(stroke:(bottom:.45pt),inset:(bottom:3pt),width:100%)[#b])).flatten())
  let thesis=if g("subtitle")==""{[#meta.title]}else{[#meta.title#linebreak()——#g("subtitle")]}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind{
    leaf({
      set par(first-line-indent:0pt,leading:4pt,justify:false)
      v(22mm);cen([昆明理工大学],n:27pt);v(10mm)
      cen([本科生毕业论文（设计）],n:22pt,f:black)
      v(23mm)
      align(center,block(width:80%,data((
        ([论文题目：],thesis),([姓　　名：],names.join("、")),([学　　号：],g("student_id")),
        ([班　　级：],g("class")),([年　　级：],g("grade")),([专　　业：],g("major")),
        ([学　　院：],g("college")),([指导教师：],g("supervisor")),([完成时间：],g("date")),
      ))))
    })
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,calc.max(1,calc.floor(g("statement_pages")))+1))}
    else{leaf({
      v(17mm);cen([作者声明],n:22pt);v(15pt)
      set text(size:14pt);set par(leading:6pt,spacing:6pt)
      [本毕业论文（设计）是在导师的指导下由本人独立撰写完成的，没有剽窃、抄袭、造假等违反道德、学术规范和其他侵权行为。对本论文（设计）的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。因本毕业论文（设计）引起的法律结果完全由本人承担。]
      parbreak()
      [毕业论文（设计）成果归昆明理工大学所有。]
      parbreak()
      [特此声明。]
      v(14mm)
      align(right,block(width:60%,data((([作者专业：],g("major")),([作者学号：],g("student_id")),([作者签名：],[]),([日期：],[　　年　月　日])))))
    },cover:false)}
    leaf({
      v(33mm)
      cen(thesis,n:22pt,f:black);v(13pt)
      cen(names.join("、"),n:16pt);v(15pt)
      if g("title_en")!=""{cen(g("title_en"),n:22pt,f:latin-serif,style:"italic");v(13pt)}
      if g("author_en")!=""{cen(g("author_en"),n:16pt,f:latin-serif,style:"italic")}
      v(1fr);cen(g("date"),n:16pt);v(13mm)
    },cover:false)
  }
  let scheme(..ns)=numbering(("一、","（一）","1.","（1）").at(ns.pos().len() - 1,default:"a."),ns.pos().last())
  let special(x)=x==[引论] or x==[引言] or x==[绪论] or x==[导论] or x==[结论] or x==[结语]
  set heading(numbering:scheme)
  show heading:it=>context{
    let l=it.level
    let nm=it.body
    let pre=if it.numbering==none or special(nm){[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if it.numbering==none or special(nm){block(above:18pt,below:18pt,sticky:true,cen(nm,n:if it.numbering==none{18pt}else{16pt},f:if it.numbering==none{face}else{black}))}
    else{
      block(above:if l==1{12pt}else{4pt},below:if l==1{12pt}else{4pt},sticky:true,
        pad(left:if l==1{0pt}else{24pt},text([#pre#nm],font:if l==1{black}else{face},size:if l==1{16pt}else if l==2{14pt}else{12pt},weight:if l <= 2{"bold"}else{"regular"})))
    }
  }
  let title(t,listed:false)=heading(t,numbering:none,outlined:listed)
  let folio(loc)=counter(page).at(loc).first()
  let toc=context{
    for e in query(heading).filter(x=>x.outlined and x.level <= 2){
      let n=if e.level==1{14pt}else{12pt}
      let pre=if e.numbering==none or special(e.body){[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(.5em)]}
      block(above:4pt,link(e.location(),pad(left:if e.level==1{0pt}else{24pt},
        text([#pre#e.body #box(width:1fr,repeat[·]) #folio(e.location())],font:if e.level==1{black}else{face},size:n,weight:if e.level==1{"bold"}else{"regular"}))))
    }
  }
  set page(..sheet,header:edge,header-ascent:4mm,footer:context move(dx:-2.5mm,cen([-#folio(here())-],n:9pt,w:"regular")),
    footer-descent:7mm,numbering:none)
  if "abstract" in slots{
    counter(page).update(1);title([摘　　要]);slots.abstract
    if meta.keywords_list.len()>0{v(18pt);label([#h(2em)#text([关键词：],size:18pt,weight:"bold")#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    counter(page).update(1)
    show heading:it=>block(above:18pt,below:18pt,cen([Abstract],n:18pt,f:latin-serif))
    title([Abstract]);slots.at("abstract-en")
    let keys=meta.keywords_en_list
    if keys.len()>0{
      let first=keys.at(0)
      let cap=upper(first.clusters().at(0,default:""))+first.clusters().slice(1).join()
      v(18pt)
      label([#text([Key words: ],size:15pt,weight:"bold")#( (cap,)+keys.slice(1) ).join("; ")])
    }
    new()
  }
  if "abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading){
    counter(page).update(1);title([目　　录]);toc;new()
  }
  counter(page).update(1);counter(heading).update(0)
  
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  for x in kids(slots.body){
    if x.func()==heading and special(x.body){
      let title=heading(depth:x.depth,numbering:none,outlined:x.at("outlined",default:true),x.body)
      if x.has("label"){[#title#x.label]}else{title}
    }else{x}
  }
  if slots.bib_entries.len()>0{
    new()
    title([主要参考文献],listed:true)
    render-bib(slots.at("bib_manual",default:none),size:12pt,leading:6pt)
    let listed=if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.sorted(key:e=>e.at("order",default:e.index)).enumerate().map(((i,e))=>e+(label:[\[#(i + 1)\]],))}
    render-bib(oni-bib-default(mode:"hanging",entries:listed),size:12pt,leading:6pt)
  }else if slots.at("bibliography",default:none) not in (none,[],[ ]){new();title([主要参考文献],listed:true);render-bib(slots.bibliography,size:12pt,leading:6pt)}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix, bare:{new();title([附　录],listed:true)})}
  if not blind and "acknowledgements" in slots{new();title([后　记],listed:true);slots.acknowledgements}
}
