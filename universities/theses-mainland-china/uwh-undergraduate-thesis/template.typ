#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let fs=(..latin-serif,..zh-fangsong)
  let paper=(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  let t(c,size:12pt,font:sf,b:false)=text(c,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let center-title(c,size:16pt,font:hf)=align(center,t(c,size:size,font:font,b:true))
  let pb()=pagebreak(weak:true)
  let folio(n)=context align(center,t(counter(page).display(n),size:10.5pt,font:latin-serif))
  let field(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,t(c,size:14pt)))
  set document(title:meta.title,author:names)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(23.7mm);align(center,image("school-wordmark.png",alt:"芜湖学院校徽及中英文校名",width:99.25mm));v(17mm)
    center-title([本科学生毕业设计（论文）],size:32pt)
    v(38mm)
    let supervisor=safe("supervisor");let rank=safe("supervisor_title")
    let long-fields=supervisor.clusters().len()>12 or rank.clusters().len()>12
    align(center,block(width:110mm,grid(columns:(26mm,1fr),column-gutter:2mm,row-gutter:10pt,align:left+bottom,
      t([题　　目],size:14pt),field(meta.title),
      t([学　　院],size:14pt),field(g("college")),t([专　　业],size:14pt),field(g("major")),
      t([学生姓名],size:14pt),field(names.join("、")),t([学　　号],size:14pt),field(safe("student_id")),
      t([指导教师],size:14pt),if long-fields{field(supervisor)}else{grid(columns:(1fr,auto,1fr),align:left+bottom,field(supervisor),t([职称],size:14pt),field(rank))},
      ..(if long-fields{(t([职称],size:14pt),field(rank))}else{()}),
      t([论文字数],size:14pt),field(g("word_count")))))
    v(1fr)
    align(center,t([完成日期　#if g("date")==""{[　年　　　月　　　日]}else{g("date")}],size:14pt))
    v(3mm)
  })
  if not meta.is_blind{
    page(..paper,header:none,footer:none,{
      v(22mm);center-title([学位论文原创性声明],size:22pt);v(19mm)
      [本人所提交的学位论文《#meta.title》是在导师的指导下，独立进行研究工作所取得的原创性成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中标明。]
      parbreak();[本声明的法律后果由本人承担。]
      v(24mm)
      align(right,[论文作者（签名）：　　　　　　　　]);v(12pt)
      align(right,[年　　　月　　　日　　])
    })
  }
  let scheme(..nums)={
    let xs=nums.pos()
    let k=xs.last()
    if g("discipline")=="science"{numbering("1.1",..xs)}
    else if xs.len()==1{[#numbering("一",k)、]}
    else if xs.len()==2{[（#numbering("一",k)）]}
    else if xs.len()==3{[#k.]}
    else if xs.len()==4{[（#k）]}else{numbering("1.1",..xs)}
  }
  set heading(numbering:scheme)
  let hd(c)=block(width:100%,sticky:true,above:7pt,below:4pt,t(c,size:14pt,font:hf,b:true))
  show heading:z=>context{
    let n=if z.numbering==none{[]}else{[#numbering(z.numbering,..counter(heading).at(z.location()))#box(width:.5em)]}
    hd(h(2em)+n+z.body)
  }
  set page(..paper,header:none,footer:folio("I"),numbering:"I",footer-descent:7mm)
  counter(page).update(1)
  if has("abstract"){
    v(40pt);center-title([摘　要]);v(20pt)
    {set text(font:fs);s("abstract")}
    if meta.keywords_list.len()>0{
      set par(first-line-indent:0pt)
      [#t([关键词：],font:hf,size:14pt,b:true)#t(meta.keywords_list.join("；"),font:fs)]
    }
    pb()
  }
  if has("abstract-en"){
    v(40pt);center-title([ABSTRACT],font:latin-sans);v(20pt)
    {set text(font:latin-serif);s("abstract-en")}
    if meta.keywords_en_list.len()>0{
      set par(first-line-indent:0pt)
      [#t([Key words: ],font:latin-serif,size:14pt,b:true)#t(meta.keywords_en_list.join("; "),font:latin-serif)]
    }
    pb()
  }
  let topheads(c)=if c in ([],none){()}else if c.func()==[].func(){c.children.filter(x=>x.func()==heading and x.depth==1)}else{()}
  if topheads(s("body")).len()>0{
    center-title([目　录],size:22pt);v(22pt)
    show outline.entry:it=>{
      set text(font:fs,size:14pt,weight:if it.element.depth==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
      pad(top:7pt,it)
    }
    outline(title:none,depth:2,indent:1.5em);pb()
  }
  set page(..paper,header:none,footer:folio("1"),numbering:"1",footer-descent:7mm)
  counter(page).update(1)
  center-title(meta.title);v(20pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:hf,size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(font:sf,size:11pt)
  if has("introduction"){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading([绪论])};s("introduction")}
  s("body")
  if has("conclusion"){{
    let section-content = s("conclusion")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading([结论]) }; section-content
  }}
  if slots.bibliography not in (none,[]){
    heading([参考文献：],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if not meta.is_blind and has("acknowledgements"){
    pb();{show heading:h=>center-title(h.body,size:18pt);heading([致　谢],numbering:none)};v(12pt);s("acknowledgements")
  }
  if has("appendix"){
    pb();{show heading:h=>center-title(h.body,size:18pt);heading([附　录],numbering:none)}
    v(12pt);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")
  }
}
