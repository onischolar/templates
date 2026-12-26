#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let authors=if blind {()}else{meta.authors.map(a=>a.name)}
  let frame=(paper:"a4",margin:(left:30mm,right:25mm,top:35mm,bottom:25mm),numbering:none)
  let chinese=zh-serif
  let rate=9pt
  let degree=g("degree",d:"academic")
  let pro=degree=="professional"
  let equivalent=degree in ("equivalent","vocational")
  let degree-name=if pro{g("professional_degree",d:"专业学位硕士")}else if equivalent{[硕士]}else{[学术学位硕士]}
  let main(l)=query(<zjnu-master-main>).any(x=>x.location().page()<=l.page())
  let centered(x,s:16pt,f:zh-sans,w:"bold",a:0pt,b:0pt)=block(width:100%,above:a,below:b,sticky:true,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    text(font:f,size:s,weight:w,x)
  }))
  let plain(x)=page(..frame,header:none,footer:none,x)
  let blank-field((k,v))=(k,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),v))
  let number(..xs)={
    let n=xs.pos().last()
    if g("subject_layout",d:"humanities")=="stem"{numbering("1.1",..xs.pos())}
    else if xs.pos().len()==1{[#numbering("一",n)、]}
    else if xs.pos().len()==2{[（#numbering("一",n)）]}
    else if xs.pos().len()==3{[#n.]}
    else{[（#n）]}
  }
  let prefix(hd)=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
  let pnum(l)=numbering(if main(l){"1"}else{"I"},counter(page).at(l).first())
  let running(l)={
    let floor=query(<zjnu-master-main>).at(0,default:none)
    if floor!=none and floor.location().page()<=l.page(){
      let q=query(heading.where(level:1)).filter(h=>h.location().page()>=floor.location().page() and h.location().page()<=l.page())
      let h=q.at(-1,default:none)
      if h!=none { centered([#prefix(h)#h.body],s:10.5pt,f:zh-serif,w:"regular") }
    }
  }
  let folio(l)=centered(pnum(l),s:10.5pt,f:latin-serif,w:"regular")
  set document(title:meta.title,author:authors)
  set text(font:chinese,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:rate,spacing:rate)
  plain({
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    set text(font:zh-kai,size:14pt)
    grid(columns:(1fr,1fr),if blind{[]}else{[学校代码　10345]},[研究类型　#g("research_type")])
    if degree=="academic" and private("confidentiality")!=""{align(right,private("confidentiality"))}
    v(59mm); centered(if pro{[硕士专业学位论文]}else{[硕士学位论文]},s:26pt)
    v(27mm); centered([题　目：#meta.title],s:18pt)
    v(18mm)
    grid(columns:(if equivalent{62mm}else{45mm},1fr),row-gutter:8pt,align:left+horizon,
      ..((if pro { (([专业学位类别],degree-name),) } else if equivalent {
        (([申请硕士学位研究生类别],if degree=="equivalent"{[同等学力]}else{[中职硕士]}),)
      } else { () })+((if pro{[学科领域]}else{[学科专业]},g("field")),)).map(blank-field).flatten())
    v(10pt)
    grid(columns:(27mm,1fr,33mm,1fr),row-gutter:12pt,align:left+horizon,
      ..(([年级],private("enrollment")),([学号],private("student_id")),
         ([研究生],authors.join("、")),([指导教师],private("supervisor")),
         ([中图分类号],g("classification")),([论文提交时间],private("date"))).map(blank-field).flatten())
  })
  plain({
    centered([扉　页],s:18pt)
    v(14mm)
    set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:7pt)
    grid(columns:(39mm,1fr),row-gutter:10pt,..(
      ([论文题目],meta.title),([作者],authors.join("、")),
      ([申请学位类别和级别],degree-name),([学科专业],g("field")),
      ([学位授予单位],if blind{[]}else{[浙江师范大学]}),([指导教师],private("supervisor")),([论文提交日期],private("date"))
    ).map(blank-field).flatten())
    if g("title_en")!=""{
      v(12mm)
      set text(font:latin-serif,lang:"en")
      grid(columns:(39mm,1fr),row-gutter:6pt,..(
        ([Title],g("title_en")),([Author],if blind{""}else{g("author_en",d:authors.join(", "))}),
        ([Degree],if pro{[Professional Master’s Degree]}else{[Master’s Degree]}),([Discipline],g("field")),
        ([Awarding institution],if blind{[]}else{[Zhejiang Normal University]}),([Supervisor],private("supervisor_en")),([Date],private("date_en"))
      ).map(blank-field).flatten())
    }
  })
  set page(..frame,header:context running(here()),header-ascent:10mm,
    footer:context folio(here()),footer-descent:2mm)
  counter(page).update(1)
  set heading(numbering:number)
  show heading: hd => context {
    let lv=hd.level
    if lv==1 { centered([#prefix(hd)#hd.body],a:0pt,b:11pt) }
    else { block(width:100%,above:if lv>=4{14pt}else{rate},below:if lv>=4{14.5pt}else{6pt},sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:5pt)
      text(font:zh-sans,weight:"bold",size:(15pt,14pt,12pt).at(lv - 2,default:12pt))[#prefix(hd)#hd.body]
    })}
  }
  let chapter(x)=heading(x,numbering:none)
  if "abstract" in slots {
    centered(meta.title,b:14pt)
    show heading: k=>centered([摘　要],s:15pt,b:14pt)
    chapter([摘要])
    set par(leading:9pt,spacing:9pt)
    slots.abstract
    if meta.keywords_list.len()>0 {
      block(above:12pt,{set par(first-line-indent:0pt);[#text(font:zh-sans,size:14pt,weight:"bold")[关键词：]#meta.keywords_list.join("；")]})
    }
    pagebreak(weak:true)
  }
  if "abstract-en" in slots {
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:(amount:1.25em,all:true))
    if g("title_en")!="" { centered(upper(g("title_en")),f:latin-serif,b:14pt) }
    show heading: k=>centered(k.body,s:15pt,f:latin-serif,b:14pt)
    chapter([ABSTRACT])
    set par(leading:9pt,spacing:9pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0 {
      block(above:12pt,{set par(first-line-indent:0pt);[#text(size:14pt,weight:"bold")[KEY WORDS: ]#lower(meta.keywords_en_list.join("; "))]})
    }
    pagebreak(weak:true)
  }
  if "abstract" in slots or "abstract-en" in slots {
    chapter([目　录])
    context for h in query(heading).filter(h=>h.outlined and h.level <= 3) {
      block(link(h.location(),pad(left:(h.level - 1)*1em,{
        set par(first-line-indent:0pt)
        [#prefix(h)#h.body#box(width:1fr,repeat[.])#pnum(h.location())]
      })))
    }
    pagebreak(weak:true)
  }
  if g("figure_list",d:false) { context {
    let fi=figure.where(kind:image)
    let ta=figure.where(kind:table)
    if query(fi).len() > 0 {outline(title:[插图清单],target:fi)}
    if query(ta).len() > 0 {outline(title:[附表清单],target:ta)}
    if (query(fi)+query(ta)).len() > 0 {pagebreak(weak:true)}
  }}
  if "symbols" in slots {
    centered([符号和缩略词说明],b:24pt)
    slots.symbols
    pagebreak(weak:true)
  }
  counter(page).update(1)
  [#metadata(none)<zjnu-master-main>]
  counter(heading).update(0)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let group(l)={
    let app=query(<zjnu-master-app>).filter(m=>m.location().page()<=l.page()).at(-1,default:none)
    if app!=none{(key:app.value,is-app:true)}else{
      let h=query(heading.where(level:1)).filter(x=>x.numbering!=none and x.location().page()<=l.page()).at(-1,default:none)
      (key:if h==none{1}else{counter(heading).at(h.location()).first()},is-app:false)
    }
  }
  let obj(sel,n)=context {
    let xs=query(sel)
    let item=xs.at(n - 1,default:none)
    if item==none{[1.#n]}else{
      let k=group(item.location())
      let i=xs.slice(0,n).filter(x=>group(x.location())==k).len()
      if k.is-app{[#k.key#i]}else{[#k.key.#i]}
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let es=math.equation.where(block:true)
  show figure.where(kind:image): set figure(supplement:[图],numbering:n=>obj(fs,n))
  show figure.where(kind:table): set figure(supplement:[表],numbering:n=>obj(ts,n))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10.5pt,font:zh-kai)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:[　])
  set math.equation(numbering:n=>[(#obj(es,n))],number-align:end)
  if "introduction" in slots {
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[绪论]}; slots.introduction; pagebreak(weak:true)
  }
  { show heading.where(level:1): h=>{if h.numbering!=none{pagebreak(weak:true)};h}; slots.body }
  if "conclusion" in slots {pagebreak(weak:true);{
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[结论] }; section-content
  }}
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true);chapter([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)
  }
  let app(n,t,source:none)={
    pagebreak(weak:true)
    let a=numbering("A",n)
    [#metadata(a)<zjnu-master-app>]
    rehead(source,if t==[]{[附录 #a]}else{[附录 #a　#t]})
  }
  if "appendix" in slots {
    let xs=nodes(slots.appendix);let k=xs.position(is-root);if k!=none{let p=xs.slice(0,k);
let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);
let a=if j==none{()}else{(p.at(j),)};let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};
xs=a+(xs.at(k),)+intro+xs.slice(k+1)}
    let n=0
    if not xs.any(is-root){n+=1;app(n,[])}
    for x in xs { if is-root(x){n+=1;app(n,x.body,source:x)}else{x} }
  }
  if not blind {
    if "acknowledgements" in slots {pagebreak(weak:true);chapter([致谢]);slots.acknowledgements}
    if "publications" in slots {pagebreak(weak:true);chapter([攻读学位期间取得的研究成果]);slots.publications}
    if g("signed_forms")!=""{
      for (i,name) in ([浙江师范大学学位论文诚信承诺书],[浙江师范大学学位论文独创性声明]).enumerate(){
        pagebreak(weak:true)
        place(top+left,dx:-30mm,dy:-35mm,image("/"+g("signed_forms").trim("/",at:start),page:i+1,width:210mm,height:297mm))
        show heading: h=>[]
        chapter(name)
      }
    } else {
      pagebreak(weak:true);chapter([浙江师范大学学位论文诚信承诺书])
      [我承诺自觉遵守《浙江师范大学研究生学术道德规范管理条例》。我的学位论文中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明并详细列出有关文献的名称、作者、年份、刊物名称和出版文献的出版机构、出版地和版次等内容。论文中未注明的内容为本人的研究成果。]
      [如有违反，本人接受处罚并承担一切责任。]
      v(15mm)
      align(right,[承诺人（研究生）：　　　　　　\ 指　导　教　师：　　　　　　])
      pagebreak(weak:true);chapter([浙江师范大学学位论文独创性声明])
      [本人声明所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。论文中除了特别加以标注和致谢的地方外，不包含其他人或其他机构已经发表或撰写过的研究成果。其他同志对本研究的启发和所做的贡献均已在论文中作了明确的声明并表示了谢意。本人完全意识到本声明的法律结果由本人承担。]
      v(6mm)
      align(right,[作者签名：　　　　　日期：　　年　　月　　日])
      centered([学位论文使用授权声明],a:12mm,b:10pt)
      [本人完全了解浙江师范大学有关保留、使用学位论文的规定，即：学校有权保留并向国家有关机关或机构送交论文的复印件和电子文档，允许论文被查阅和借阅，可以采用影印、缩印或扫描等手段保存、汇编学位论文。同意浙江师范大学可以用不同方式在不同媒体上发表、传播论文的全部或部分内容。]
      [保密的学位论文在解密后遵守此协议。]
      v(6mm)
      align(right,[作者签名：　　　　导师签名：　　　　日期：　　年　　月　　日])
    }
  }
}
