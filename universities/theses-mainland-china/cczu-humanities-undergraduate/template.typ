#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let hum=true
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let english=latin-serif
  let sheet=(paper:"a4",margin:(left:25mm,right:25mm,top:28mm,bottom:25mm))
  let leaf(x,margin:sheet.margin)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,x)
  let new()=pagebreak(weak:true)
  let cen(x,n:16pt,f:face,w:"bold",lead:4pt)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let plain(x)=block({set par(first-line-indent:0pt);x})
  let name=if meta.is_blind{[学校]}else{[常州大学]}
  let sig(n)=line(length:n,stroke:.35pt)
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  leaf({
    if p("student_id")!=""{align(right,text([学号：#p("student_id")],weight:"bold",size:10.5pt))}
    v(15mm)
    if not meta.is_blind{cen([常 州 大 学],n:34pt,lead:3pt)}else{v(34pt)}
    v(13mm);cen([毕业论文（设计）],n:32pt)
    if g("year")!=""{v(7pt);cen([（#g("year") 届）],n:16pt)}
    v(22mm)
    let val(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),cen(x,n:14pt,w:"regular"))
    let txt(x)=text(x,size:14pt,weight:"bold")
    let field(k,v)=(txt(k),val(v))
    grid(columns:(35mm,1fr),column-gutter:2pt,row-gutter:12pt,align:left+horizon,
      ..field([题　　目],meta.title),..field([学　　生],authors.join("、")))
    v(12pt)
    grid(columns:(35mm,1fr,39mm,1fr),column-gutter:2pt,row-gutter:11pt,align:left+horizon,
      ..field([学　　院],p("college")),..field([专业班级],g("major_class")),
      ..field([校内指导教师],p("supervisor")),..field([专业技术职务],p("rank")),
      ..field([校外指导老师],p("external")),..field([专业技术职务],p("rank_ext")))
    v(1fr)
    if p("date")!=""{cen(p("date"),n:14pt)}
    v(10mm)
  },margin:(x:31.75mm,y:25.4mm))
  if p("signed_pdf")!=""{oni-embed-pdf-pages(p("signed_pdf"),pages:(1,))}
  else{leaf({
    v(20mm);cen(if meta.is_blind{[毕业论文（设计）独创性声明]}else{[常州大学毕业论文（设计）独创性声明]})
    v(15pt)
    [本人声明所呈交的毕业（设计）论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得#name 或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
    v(18pt)
    align(center,plain([#(if hum{[作者签名]}else{[论文作者签名]})：#sig(23mm)　　日期：　　年　　月　　日]))
    v(28mm);cen(if meta.is_blind{[毕业论文（设计）使用授权声明]}else{[常州大学毕业论文（设计）使用授权声明]})
    v(15pt)
    [#name 有权保留本人所送交毕业（设计）论文的复印件和电子文档，可以采用影印、缩印或其他复制手段保存论文。本人电子文档的内容和纸质论文的内容相一致。除在保密期内的保密论文外，允许论文被查阅和借阅，可以公布（包括刊登）论文的全部或部分内容。论文的公布（包括刊登）授权#name 办理。]
    v(18pt)
    grid(columns:(1fr,1fr),row-gutter:9pt,
      [#(if hum{[作者签名]}else{[论文作者签名]})：#sig(24mm)],[#(if hum{[指导老师签名]}else{[导师签名]})：#sig(24mm)],
      [日期：　　年　　月　　日],[日期：　　年　　月　　日])
  })}
  let scheme=g("heading_scheme",d:0)
  let num(..x)={
    let a=x.pos();let lv=a.len();let n=a.last()
    if scheme==4{if lv==1{numbering("1.",n)}else{a.map(str).join(".")}}
    else if scheme==3{if lv==1{[第#numbering("一",n)章]}else if lv==2{[第#numbering("一",n)节]}else if lv==3{numbering("一、",n)}else{numbering("（一）",n)}}
    else if scheme==2{if lv==1{[第#numbering("一",n)章]}else if lv==2{numbering("一、",n)}else if lv==3{numbering("（一）",n)}else{numbering("1．",n)}}
    else if scheme==1 or hum{if lv==1{numbering("一、",n)}else if lv==2{numbering("（一）",n)}else if lv==3{numbering("1．",n)}else{numbering("（1）",n)}}
    else{if lv==1{numbering("一、",n)}else{a.map(str).join(".")}}
  }
  let main(l)=query(<cczu-main>).any(q=>q.location().page()<=l.page())
  let folio(l)=if main(l){str(counter(page).at(l).first())}else{numbering("I",counter(page).at(l).first())}
  let foot()=context{
    if main(here()){
      let end=query(<cczu-end>).first().location()
      cen([第#folio(here())页，共#folio(end)页],n:12pt,w:"regular")
    }
  }
  let head()=context{
    if main(here()) and not meta.is_blind{cen([常州大学本科毕业论文（设计）],n:12pt,w:"regular")}
  }
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(1em)]}
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context text([#pre(k)#k.body],font:face,size:if lv==1{14pt}else{12pt},weight:if lv<=3{"bold"}else{"regular"})
    block(width:100%,above:9pt,below:9pt,sticky:true,h)
  }
  set page(..sheet,header:head(),header-ascent:5mm,footer:foot(),footer-descent:2mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    [#metadata([摘要])<cczu-front>];v(16mm);cen(meta.title);v(15pt)
    if hum{[#strong[摘　要]：#slots.abstract]}else{plain([#strong[摘　要]：]);slots.abstract}
    if meta.keywords_list.len()>0{v(18pt);plain([#strong[关键词]：#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract-en" in slots{
    [#metadata([Abstract])<cczu-front>];v(16mm);cen(g("title_en"),f:english);v(15pt)
    {set text(font:english,lang:"en")
      [#strong[Abstract]: #slots.at("abstract-en")]
      if meta.keywords_en_list.len()>0{v(18pt);plain([#strong(if hum{[Key Words]}else{[Key words]}): #meta.keywords_en_list.join(", ")])}}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    [#metadata([目录])<cczu-front>];v(4mm);cen([目　　录]);v(18pt)
    context{
      let row=(k,lab,level)=>block(above:6pt,link(k,pad(left:level*18pt,
        text([#lab #box(width:1fr,repeat[.]) #folio(k)],font:face,size:12pt))))
      for h in query(<cczu-front>){row(h.location(),h.value,0)}
      let apps=query(<cczu-app>)
      let limit=apps.at(0,default:none)
      for h in query(heading).filter(x=>x.outlined and x.level<=3 and (limit==none or x.location().page() < limit.location().page())){row(h.location(),[#pre(h)#h.body],h.level - 1)}
      for a in apps{row(a.location(),[附录#a.value],0)}
    }
    new()
  }
  if "symbols" in slots{
    [#metadata([术语表])<cczu-front>];cen([术 语 表]);v(18pt);slots.symbols;new()
  }
  counter(page).update(1);[#metadata(none)<cczu-main>]
  counter(heading).update(0)
  let number(sel,n)=context{
    let all=query(sel);let cur=all.at(n - 1,default:none)
    let apps=query(<cczu-app>)
    if cur==none or apps.len()==0{n}else{
      let app=apps.filter(a=>a.location().page()<=cur.location().page()).at(-1,default:none)
      if app==none{n}else{
        let start=app.location().page()
        [#app.value#all.slice(0,calc.min(n,all.len())).filter(a=>a.location().page()>=start).len()]
      }
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show table:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<cczu-caption-en>]
      cen([#lang #number(if lang=="Figure"{fs}else{ts},counter(if lang=="Figure"{fs}else{ts}).at(f.location()).first())#h(2em)#txt],
        n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:face,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:0pt,justify:true)
    if k.body.func()==align{k.body.body}else{k.body}
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{
      show block.where(above:.35em):k=>block(above:4pt,k.body)
      x
    }
    f
  }
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt,f:face,w:"regular"))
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
  let es=math.equation.where(block:true)
  set math.equation(numbering:n=>[(#number(es,n))],number-align:right)
  show footnote.entry:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  set footnote(numbering:n=>context{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{all.slice(0,calc.min(n,all.len())).filter(x=>x.location().page()==current.location().page()).len()}
    str(i)
  })
  slots.body
  if slots.bibliography!=none{new();title([参考文献]);v(8pt)
    render-bib(slots.bibliography,size:12pt,leading:6pt)}
  if not meta.is_blind and "acknowledgements" in slots{new();title([致谢]);slots.acknowledgements}
  if "appendix" in slots{
    new()
    let a=slots.appendix;let groups=kids(a).filter(x=>x.func()==heading and x.depth==1)
    if groups.len()==0{[#metadata("A")<cczu-app>];title([附录A]);a}
    else{
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[附录#numbering("A",n.pos().first())]}else{n.pos().map(str).join(".")})
      show heading.where(level:1):k=>{
        new()
        context{
          let a=numbering("A",counter(heading).at(k.location()).first())
          [#metadata(a)<cczu-app>]
          cen(pre(k));cen(k.body,n:14pt)
        }
      }
      let xs=kids(a);let first=xs.position(x=>x.func()==heading and x.depth==1)
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      (xs.at(first),).join()+prefix.join()+xs.slice(first+1).join()
    }
  }
  [#metadata(none)<cczu-end>]
}
