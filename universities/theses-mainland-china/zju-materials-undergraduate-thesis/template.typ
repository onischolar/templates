#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if blind{""}else{g(k)}
  let cn=zh-fangsong
  let paper=(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  let odd()={
    [#metadata(none)<zju-recto-tail>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<zju-recto-start>]
  }
  let recto-blank(p)=(query(<zju-recto-tail>).any(e=>e.location().page()==p - 1) and
    query(<zju-recto-start>).any(e=>e.location().page()==p + 1) and
    not query(<zju-recto-start>).any(e=>e.location().page()==p))
  let tx(c,size:12pt,b:false)=text(c,font:cn,size:size,weight:if b{"bold"}else{"regular"})
  let title(c,size:16pt)=align(center,tx(c,size:size,b:true))
  let field(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),align(center,tx(c,size:16pt)))
  let folio(n,odd-only:false)=context if not recto-blank(here().page()) and (not odd-only or calc.odd(here().page())){
    align(center,text(counter(page).display(n),font:latin-serif,size:10.5pt))
  }
  let tag(on)=box(width:9pt,height:9pt,stroke:.4pt,align(center+horizon,if on{[×]}else{[]}))
  let secret=g("classification")=="secret"
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    align(right,tx([涉密论文 #tag(secret)　公开论文 #tag(not secret)],size:10.5pt))
    v(10mm);align(center,image("wordmark.jpg",width:108mm, alt: "浙江大学校名"))
    v(8mm);title([本科生毕业论文（设计）],size:26pt);v(5mm)
    align(center,image("crest.jpg",width:30mm,height:30mm,fit:"stretch", alt: "浙江大学校徽"));v(9mm)
    align(center,block(width:117mm,grid(columns:(32mm,1fr),column-gutter:4mm,align:left+bottom,tx([题目],size:16pt),field(tx(meta.title,size:16pt,b:true)))));v(12mm)
    align(center,block(width:117mm,grid(columns:(32mm,1fr),column-gutter:4mm,row-gutter:21pt,align:left+bottom,
      tx([姓名与学号],size:16pt),field((names.join("、"),safe("student_id")).filter(x=>x!="").join("　")),
      tx([指导教师],size:16pt),field(safe("supervisor")),tx([年级与专业],size:16pt),field(g("year_major")),
      tx([所在学院],size:16pt),field([材料科学与工程学院]),tx([提交日期],size:16pt),field(g("date")))))
  })
  odd()
  set page(..paper,header:none,footer:folio("I",odd-only:true),numbering:"I")
  counter(page).update(1)
  if not blind{
    title([毕业论文（设计）原创性声明]);v(10pt)
    [本人郑重声明：所呈交的毕业论文（设计）是本人在导师的指导下，严格按照学校和学院有关规定完成的，不存在学术不端行为。除文中特别加以标注和致谢的地方外，本论文（设计）不包含其他个人或集体已经发表或撰写过的研究成果，也不包含为获得浙江大学或其他教育机构的学位或证书而使用过的材料。对本研究做出贡献的个人和集体，均已在文中明确说明并表示谢意。]
    v(10pt);align(right,[毕业论文（设计）作者签名：　　　　　　　　　 签字日期：　　　年　　月　　日])
    v(32pt);title([毕业论文（设计）使用授权书]);v(10pt)
    [本人完全了解浙江大学有权保留并向国家有关部门或机构送交本论文（设计）的复印件和电子版，允许本论文（设计）被查阅和借阅。本人授权浙江大学可以将本论文（设计）的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编本论文（设计）。]
    parbreak();[（涉密毕业论文（设计）在解密后适用本授权书。）]
    v(9pt);align(center,[毕业论文（设计）作者签名：　　　　　　导师签名：　　　　　　    签字日期：　　年　月　日　　　签字日期：　　年　月　日])
    odd()
  }
  if has("abstract"){
    title([摘要]);v(12pt);s("abstract");v(12pt)
    if meta.keywords_list.len()>0{[关键词：#meta.keywords_list.join("；")]}
    odd()
  }
  if has("abstract-en"){
    title([Abstract]);v(12pt);s("abstract-en");v(12pt)
    if meta.keywords_en_list.len()>0{[Keywords: #meta.keywords_en_list.join("; ")]}
    odd()
  }
  let hd(c)=if c in (none,[]){()}else if c.func()==[].func(){c.children}else{(c,)}
  if hd(s("body")).any(x=>x.func()==heading and x.depth==1){
    title([目录]);v(10pt);tx([第一部分 毕业论文（设计）],b:true)
    show outline.entry:it=>{
      let d=it.element.depth
      set text(font:cn,size:12pt,weight:if d==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      pad(top:if d==1{12pt}else{6pt},it)
    }
    outline(title:none,depth:3,indent:1em)
    if not blind and g("portfolio_pdf")!=""{
      v(12pt);tx([第二部分 文献综述和开题报告],b:true)
      for (k,t) in (("review_page",[一、文献综述]),("proposal_page",[二、开题报告]),
        ("translation_page",[三、外文翻译]),("original_page",[四、外文原文])){
        v(6pt);block(width:100%,{t;if g(k)!=""{box(width:1fr,repeat([.]));g(k)}})
      }
    }
    odd()
  }
  set page(..paper,header:none,footer:none,numbering:none)
  set par(first-line-indent:0pt)
  v(1fr);title([第一部分],size:26pt);v(15pt);title([毕业论文（设计）],size:26pt);v(1fr)
  odd()
  let hdr=context{
    if recto-blank(here().page()){return}
    set par(first-line-indent:0pt,spacing:0pt,leading:1pt)
    align(if calc.odd(here().page()){right}else{left},tx(if calc.odd(here().page()){meta.title}else{[浙江大学本科生毕业论文（设计）]},size:9pt))
    v(2pt);line(length:100%,stroke:.72pt)
  }
  set page(..paper,header:hdr,header-ascent:0pt,footer:folio("1"),numbering:"1")
  counter(page).update(1)
  set par(first-line-indent:(amount:2em,all:true))
  let num(..n)={
    let x=n.pos()
    if x.len()==1{[第#numbering("一",x.first())章]}else{numbering("1.1",..x)}
  }
  set heading(numbering:num)
  let sty(h)=context{
    let d=h.depth
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    let sz=(16pt,15pt,14pt).at(d - 1,default:14pt)
    set par(first-line-indent:0pt,leading:sz,spacing:sz,justify:false)
    block(sticky:true,width:100%,above:12pt,below:6pt,
      align(if d==1{center}else{left},tx(n+h.body,size:sz,b:true)))
  }
  show heading:sty
  let fmt(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),n)
  show figure.where(kind:image):set figure(supplement:[图],numbering:fmt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fmt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:set text(font:cn,size:10.5pt)
  show table.cell:set text(font:cn,size:10.5pt)
  set math.equation(numbering:n=>[(#fmt(n))])
  {
    show heading.where(depth:1):h=>{
      odd()
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      sty(h)
    }
    if has("body"){s("body")}
  }
  if slots.bibliography not in (none,[]){
    odd();heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:10.5pt,entry-spacing:10.5pt)
  }
  if has("appendix"){odd();heading([附录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  if not blind{
    if has("resume"){odd();heading([作者简历],numbering:none);s("resume")}
    if has("acknowledgements"){if not has("resume"){odd()};heading([致谢],numbering:none);s("acknowledgements")}
    if g("portfolio_pdf")!=""{
      odd();set page(..paper,header:none,footer:none,numbering:none)
      v(1fr);title([第二部分],size:26pt);v(15pt);title([文献综述和开题报告],size:26pt);v(1fr)
      odd();oni-embed-pdf-pages(g("portfolio_pdf"),pages:range(1,1+calc.floor(calc.max(1,meta.at("portfolio_pages",default:1)))))
    }
    if g("attachments_pdf")!=""{odd();oni-embed-pdf-pages(g("attachments_pdf"),pages:range(1,1+calc.floor(calc.max(1,meta.at("attachment_pages",default:1)))))}
  }
}
