#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let p(k)=if blind{""}else{g(k)}
  let doctorate=g("doctorate")==true
  let professional=g("professional")==true
  let degree=(if doctorate{"博士"}else{"硕士"})+"学位论文"
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let leaf(x,margin:sheet.margin)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,{set par(spacing:0pt);x})
  let new()=pagebreak(weak:true)
  let kids(x)=if x.func()==[].func(){x.children}else{(x,)}
  let cen(x,n:16pt,f:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let note(x)=block({set par(first-line-indent:0pt,leading:8pt);x})
  let two(a,b)=grid(columns:(1fr,1fr),column-gutter:10pt,a,b)
  let field(x,l)=grid(columns:(l,1fr),row-gutter:8pt,column-gutter:8pt,align:left+horizon,
    ..x.map(((a,b))=>(text(a,font:face,size:16pt),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),
      cen(b,n:16pt,f:zh-kai,w:"regular")))).flatten())
  let put(k,count)=oni-embed-pdf-pages(g(k),pages:range(1,calc.max(1,calc.floor(g(count)))+1))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if blind and g("anonymous_cover_pdf")!=""{put("anonymous_cover_pdf","anonymous_cover_pages")}
  else{leaf({
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    let val(x)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),cen(x,n:14pt,f:face,w:"regular"))
    let tag(x)=text(x,font:face,size:14pt)
    grid(columns:(24mm,1fr,36mm,28mm,1fr),row-gutter:7pt,align:left+horizon,
      tag([分类号]),val(g("class_code")),[],tag([学校代码]),val([10674]),
      tag([U D C]),val(g("udc")),[],tag([密　级]),val(g("secrecy")))
    v(22mm)
    align(center,image("school-name.png",width:135mm))
    v(13mm);cen(degree,n:18pt,w:"regular")
    v(5pt);cen(if professional{[（专业学位）]}else{[（学术学位）]},n:16pt,w:"regular")
    v(1fr)
    cen(meta.title,n:24pt,f:face,w:"regular")
    if g("title_en")!=""{v(9pt);cen(g("title_en"),n:16pt,f:latin-serif,w:"regular")}
    v(1fr)
    align(center,block(width:96%,field((
      ([研 究 生 姓 名],names.join("、")),([指导教师姓名、职称],p("supervisor")),
      ([学　科　专　业],g("major")),([研　究　方　向],g("research")),
      ([论文工作起止日期],p("work_date")),([论 文 提 交 日 期],p("submitted")),
    ),62mm)))
    v(7mm)
  },margin:(left:32mm,right:25mm,top:28mm,bottom:27mm))}
  if not blind{
    if meta.twoside{leaf([])}
    if p("statement_pdf")!=""{
      put("statement_pdf","statement_pages")
      if meta.twoside and calc.odd(calc.max(1,calc.floor(g("statement_pages")))){leaf([])}
    }
    else{
      leaf({
        set text(size:14pt);set par(leading:6pt,spacing:0pt)
        cen([一　遵守学术行为规范承诺]);v(6pt)
        [本人已熟知并愿意自觉遵守《昆明理工大学研究生学术规范实施细则（试行）》的所有内容，承诺所提交的毕业和学位论文是终稿，不存在学术不端行为，且论文的纸质版与电子版内容完全一致。]
        v(11pt);cen([二　独创性声明]);v(6pt)
        [本人声明所提交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得昆明理工大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。本人完全意识到本声明的法律结果由本人承担。]
        v(11pt);cen([三　关于论文使用授权的说明]);v(6pt)
        [本人完全了解昆明理工大学有关保留使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。（保密的论文在解密后应遵守此规定）]
        parbreak()
        [本学位论文属于（必须在以下相应方框内打“√”，否则一律按“非保密论文”处理）：#linebreak()
         1．保密论文：□ 本学位论文属于保密。#linebreak()
         2．非保密论文：□ 本学位论文属于内部论文，网上延后公开。#linebreak()
         　　　　　　　□ 本学位论文不属于保密范围，适用本授权书。]
        parbreak()
        [是否同意授权以下单位（必须在以下相应方框内打“√”，否则一律按“同意授权”处理）：]
        note([□ 同意授权　　□ 不同意授权])
        [将本人学位论文著作权中的数字化复制权、发行权、汇编权和信息网络传播权的专有使用权在全世界范围内授予中国学术期刊（光盘版）电子杂志社，并在《中国优秀博硕士学位论文全文数据库》和 CNKI 系列数据库中出版。]
        v(18pt);note(two([研究生本人签名：#box(width:31mm,stroke:(bottom:.45pt))],[签字日期：20　　年　月　日]))
        v(12pt);note(two([研究生导师签名：#box(width:31mm,stroke:(bottom:.45pt))],[签字日期：20　　年　月　日]))
      })
      if meta.twoside{leaf([])}
    }
  }
  let scheme(..ns)={
    let n=ns.pos()
    numbering("1.1.1.1",..n)
  }
  let head(loc)=query(heading.where(level:1)).filter(x=>x.location().page() <= loc.page()).at(-1,default:none)
  let chapter(loc)={
    let h=query(heading.where(level:1)).filter(x=>x.numbering!=none and x.location().page() <= loc.page()).at(-1,default:none)
    if h==none{1}else{counter(heading).at(h.location()).first()}
  }
  let in-body(l)=query(<kmust-body>).any(x=>x.location().page()<=l.page())
  let front-n(l)={
    let p=l.page()
    let es=query(<kmust-front>).filter(x=>x.location().page()<=p)
    if es.len()==0{1}else{
      let origin=es.first().location().page()
      let gaps=0
      for e in es{
        let a=e.location().page()
        if calc.even(1+a - origin+gaps){gaps+=1}
      }
      1+p - origin+gaps
    }
  }
  let folio(loc)=if in-body(loc){numbering("1",..counter(page).at(loc))}else{numbering("I",front-n(loc))}
  let blank(l)={
    let p=l.page()
    let last=query(<kmust-front-end>).filter(x=>x.location().page() < p).at(-1,default:none)
    let start=query(<kmust-front>).filter(x=>x.location().page()<=p).at(-1,default:none)
    meta.twoside and not in-body(l) and last!=none and start!=none and start.location().page()<=last.location().page()
  }
  let pagehead=context if not blank(here()){
    let h=head(here())
    let en=h!=none and h.body==[Abstract]
    let n=if in-body(here()){counter(page).get().first()}else{front-n(here())}
    let label=if calc.even(n){if blind{[]}else{[昆明理工大学#degree]}}else if en{[Abstract]}
      else if h==none{[]}else if h.numbering==none{h.body}
      else{[#numbering(scheme,counter(heading).at(h.location()).first()) #h.body]}
    if label!=[]{
      layout(size=>{
        let t=text(label,font:face,size:10.5pt)
        align(center,scale(x:calc.min(1,size.width/measure(t,width:1600pt).width)*100%,reflow:true,t))
      })
      line(length:100%,stroke:.5pt)
    }
  }
  set heading(numbering:scheme)
  show heading:it=>context{
    let l=it.level
    let n=(16pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    let pre=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}
    if l==1{
      let f=if it.body==[Abstract]{latin-serif}else{black}
      block(above:20pt,below:20pt,sticky:true,cen([#pre#it.body],n:n,f:f))
    }else{
      set par(first-line-indent:0pt,leading:20pt - n,justify:true)
      block(above:if l==2{12pt}else{6pt},below:if l==2{12pt}else if l==3{0pt}else{6pt},
        sticky:true,text([#pre#it.body],font:black,size:n,weight:"bold"))
    }
  }
  let title(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let toc=context{
    for e in query(heading).filter(x=>x.outlined and x.level <= 3){
      let pre=if e.numbering==none{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
      block(above:6pt,link(e.location(),pad(left:(e.level - 1)*28pt,
        text([#pre#e.body #box(width:1fr,repeat[.]) #folio(e.location())],font:if e.level==1{black}else{face},size:14pt))))
    }
  }
  let number(sel,n)=context{
    let all=query(sel)
    let target=all.at(n - 1,default:none)
    if target==none{[1.#n]}else{
      let bucket(loc)={
        let idx=query(<kmust-app>).filter(x=>x.location().page() <= loc.page()).len()
        if idx>0{numbering("A",idx)}else{chapter(loc)}
      }
      let c=bucket(target.location())
      let i=all.slice(0,calc.min(n,all.len())).filter(x=>bucket(x.location())==c).len()
      [#(c).#i]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  let kw(label,items,sep)=if items.len()>0{v(9pt);note([#text(label,size:14pt,weight:"bold")#items.join(sep)])}
  set page(..sheet,header:pagehead,header-ascent:3mm,footer:context if not blank(here()){move(dx:-2.5mm,cen(folio(here()),n:9pt,f:latin-serif,w:"regular"))},
    footer-descent:2.5mm,numbering:none)
  let front-next()={
    [#metadata(none)<kmust-front-end>]
    if meta.twoside{pagebreak(weak:true,to:"odd")}else{new()}
  }
  counter(page).update(1)
  if "abstract" in slots{
    [#metadata(none)<kmust-front>];title([摘　要]);slots.abstract
    kw([关键词：],meta.keywords_list,"；");front-next()
  }
  if "abstract-en" in slots{
    [#metadata(none)<kmust-front>]
    set text(font:latin-serif,lang:"en")
    title([Abstract]);slots.at("abstract-en")
    kw([Key Words: ],meta.keywords_en_list,"; ");front-next()
  }
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{[#metadata(none)<kmust-front>];title([目　录]);toc;front-next()}
  if "symbols" in slots{[#metadata(none)<kmust-front>];title([主要符号表]);slots.symbols;front-next()}
  counter(page).update(1);[#metadata(none)<kmust-body>];counter(heading).update(0)
  show heading.where(level:1):it=>{if it.numbering!=none{new()};it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      cen([#lang #number(if lang=="Figure"{fs}else{ts},counter(if lang=="Figure"{fs}else{ts}).at(f.location()).first())#h(2em)#txt],
        n:12pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:0pt,justify:true)
    if k.body.func()==align{k.body.body}else{k.body}
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{
      show block.where(above:.35em):k=>block(above:4pt,k.body)
      align(center,x)
    }
    block(above:8pt,below:10pt,f)
  }
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{
          block(inset:(bottom:5pt),cen([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:12pt,f:face,w:"regular"))
        })
        table(columns:t.columns,table.header(r,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:.6pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  show figure.where(kind:table):f=>{
    if f.caption==none or f.body.func()!=[].func(){chart(f)}
    else{
      let extra=f.body.children.last()
      show figure.caption.where(position:top):k=>[
        #k
        #{
          show block.where(above:.35em):x=>if x.body.func()!=align{translated(f,x.body,"Table")}
          extra
        }
      ]
      show block.where(above:.35em):x=>if x.body.func()==align{annotate(x)}
      chart(f)
    }
  }
  show figure:f=>if f.kind in ("theorem","proof","algorithm","lemma","definition"){block(above:8pt,below:8pt,f)}else{f}
  set math.equation(numbering:n=>[(#number(eq,n))],number-align:right)
  show footnote.entry:set text(font:face,size:10.5pt)
  slots.body
  if slots.bibliography!=none{
    new();title([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:9.5pt)
  }
  if "appendix" in slots{
    let a=kids(slots.appendix)
    let top(x)=x.func()==heading and x.depth==1
    let j=0
    new()
    let first=a.position(top)
    if first==none{[#metadata(none)<kmust-app>];title([附录 A])}
    else{
      let intro=a.slice(0,first)

      a=(a.at(first),)+intro+a.slice(first+1)
    }
    for x in a{
      if top(x){
        if j>0{new()}
        j+=1
        [#metadata(none)<kmust-app>]
        let lbl=x.at("label",default:none)
        let h=title([附录 #numbering("A",j)　#x.body])
        if lbl==none{h}else{[#h#lbl]}
      }else{x}
    }
  }
  if not blind and "publications" in slots{
    new();title([攻读#(if doctorate{[博士]}else{[硕士]})学位期间的研究成果]);slots.publications
  }
  if not blind and "acknowledgements" in slots{new();title([致谢]);slots.acknowledgements}
}
