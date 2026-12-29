#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let p=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let n=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let private(k)=if meta.is_blind{""}else{g(k)}
  let professional=g("degree")=="professional"
  let f=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let kf=(..latin-serif,..zh-kai)
  let t(c,size:12pt,font:f,b:false)=text(c,size:size,font:font,weight:if b{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
  let ctr(c,size:18pt,font:hf,b:true)=align(center,t(c,size:size,font:font,b:b))
  let pb()=pagebreak(weak:true)
  let line(c)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),align(center,c))
  let boxmark(k)=if g("disclosure")==k{[■]}else{[□]}
  let category=("public":"公开","internal":"内部","secret":"秘密","confidential":"机密").at(g("classification_level"),default:"公开")
  let folio(mode)=context align(center,t(counter(page).display(mode),size:9pt,font:latin-serif))
  let run=context block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2.8pt),
    align(center,t(if calc.odd(counter(page).get().first()){meta.title}else{[福建理工大学硕士学位论文]},size:10.5pt)))
  set document(title:meta.title,author:n)
  set page(..p,header:none,footer:none)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  page(..p,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    grid(columns:(auto,118pt,1fr,auto,97pt),column-gutter:5pt,row-gutter:13pt,align:bottom,
      t([分 类 号],size:10.5pt),line(t(g("classification"),size:10.5pt)),[],t([密级],size:10.5pt),line(t(category,size:10.5pt)),
      t([学校代码],size:10.5pt),line(t([10388],size:10.5pt)),[],t([学号],size:10.5pt),line(t(private("student_id"),size:10.5pt)))
    v(69pt);align(center,image("official-wordmark.png",alt:"福建理工大学校徽及中英文校名",width:298pt))
    v(38pt);ctr(if professional{[硕士专业学位研究生学位（毕业）论文]}else{[学术型硕士研究生学位（毕业）论文]},size:22pt,b:false)
    v(52pt);align(center,block(width:420pt,{set par(leading:13pt,spacing:13pt);ctr(meta.title,size:22pt,font:kf)}))
    v(70pt)
    align(center,block(width:376pt,grid(columns:(136pt,1fr),column-gutter:9pt,row-gutter:14pt,align:left+bottom,
      t(if professional{[专 业 名 称：]}else{[学 科 专 业：]},size:14pt),line(t(g("discipline"),size:14pt)),
      t([研 究 方 向：],size:14pt),line(t(g("direction"),size:14pt)),
      t([研 究 生 姓 名：],size:14pt),line(t(n.join("、"),size:14pt)),
      t([指导教师、职称：],size:14pt),line(t(private("supervisor"),size:14pt)),
      t([所 在 学 院：],size:14pt),line(t(g("department"),size:14pt)),
      t([答辩委员会主席签名：],size:14pt),line([]))))
    v(1fr);ctr(if g("date")==""{[二〇　　年　　月]}else{g("date")},size:14pt,font:f,b:false);v(3pt)
  })
  if not meta.is_blind{
    {
      set par(leading:13pt,spacing:13pt)
      ctr([一　遵守学术行为规范承诺],size:14pt);v(12pt)
      [本人已熟知并愿意自觉遵守《福建理工大学研究生培养与学位授予工作中学术规范实施办法》的所有内容，承诺所提交的毕业和学位论文是终稿，不存在学术造假或学术不端行为，且论文的纸质版与电子版内容完全一致。]
      v(25pt);ctr([二　独创性声明],size:14pt);v(13pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得福建理工大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
      v(25pt);ctr([三　关于论文使用授权的说明],size:14pt);v(13pt)
      [本学位论文作者完全了解福建理工大学有权保留并向国家有关部门或机构送交本论文的复印件和磁盘，允许论文被查阅和借阅。本人授权福建理工大学可以将学位论文的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      [本学位论文属于（必须在以下相应方框内打“√”，否则一律按“公开论文”处理）：]
      [1、保密论文：#boxmark("secret") 本学位论文属于保密，在 #if g("disclosure")=="secret"{g("disclosure_year")}else{[　　　]} 年解密后适用本授权书。]
      [2、限制级论文：#boxmark("limited") 本学位论文属于延迟公开，在 #if g("disclosure")=="limited"{g("disclosure_year")}else{[　　　]} 年公开后适用本授权书。]
      [3、公开论文：#boxmark("public") 本学位论文不属于保密和延迟公开范围，适用本授权书。]
      v(20pt)
      block(width:100%,breakable:false,{
        [研究生本人签名：　　　　　　　　　　签字日期：　　　年　　月　　日];v(10pt)
        [研究生导师签名：　　　　　　　　　　签字日期：　　　年　　月　　日]
      })
    }
    pb()
  }
  let en=meta.at("title_en",default:"")
  let children(c)=if c in (none,[]){()}else if c.func()==[].func(){c.children}else{(c,)}
  let long=children(s("body")).any(x=>x.func()==heading and x.depth==1)
  let nums(..ns)={
    let z=ns.pos()
    if z.len()==1{[第#numbering("一",z.first())章]}else{numbering("1.1",..z)}
  }
  set heading(numbering:nums)
  let front(c,size:14pt,font:hf)=align(center,t(c,size:size,font:font,b:true))
  let hidden-title(c)=heading(c,numbering:none,outlined:true)
  if has("abstract") or has("abstract-en") or long{
    set page(..p,header:none,footer:folio("I"),numbering:"I",footer-descent:20%)
    counter(page).update(1)
    if has("abstract"){
      front(meta.title,size:18pt);v(30pt)
      {show heading:it=>front(it.body);hidden-title([中文摘要])};v(22pt)
      s("abstract")
      if meta.keywords_list.len()>0{v(8pt);[ #t([关键词：],font:hf,b:true)#t(meta.keywords_list.join("，"),font:hf,b:true)]}
      pb()
    }
    if has("abstract-en"){
      {set text(font:latin-serif)
        if en not in ("",none){front(en,size:15pt,font:latin-serif);v(29pt)}
        {show heading:it=>front(it.body,font:latin-serif);hidden-title([Abstract])};v(22pt)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{v(8pt);[*Key words:* #meta.keywords_en_list.join(", ")]}}
      pb()
    }
    if long{
      front([目录],size:16pt);v(30pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:21pt)
      pb()
    }
    if has("symbols"){{show heading:it=>front(it.body);hidden-title([主要符号表])};v(22pt);s("symbols");pb()}
  }
  set page(..p,header:run,footer:folio("1"),numbering:"1",header-ascent:16%,footer-descent:20%)
  counter(page).update(1)
  let style(it)=context{
    let q=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    let sz=(18pt,16pt,15pt,12pt).at(calc.min(it.depth,4)-1)
    let gap=(32pt,19pt,12pt,7pt).at(calc.min(it.depth,4)-1)
    block(width:100%,sticky:true,above:6pt,below:gap,
      if it.depth==1{ctr(q+it.body,size:sz)}else{t(q+it.body,size:sz,font:hf,b:true)})
  }
  show heading:style
  let chapter-num(i)=numbering("1-1",calc.max(1,counter(heading).get().first()),i)
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:10pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:5.25pt,spacing:5.25pt,first-line-indent:0pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(leading:1pt,spacing:1pt,first-line-indent:0pt)
  show figure.where(kind:table):fig=>context{
    let pieces=children(fig.body)
    let tab=pieces.find(x=>x.func()==table)
    let head=if tab==none{none}else{tab.children.at(0,default:none)}
    if fig.caption==none or tab==none or head==none or head.func()!=table.header or tab.children.any(x=>x.func()==table.hline){fig}else{
      let n=tab.columns.len()
      let num=numbering(fig.numbering,..counter(figure.where(kind:table)).at(fig.location()))
      let continuation=table.cell(colspan:n,inset:0pt,context if here().page()>fig.location().page(){
        block(above:0pt,below:0pt,inset:(bottom:6pt),ctr([续表#num #fig.caption.body],size:10.5pt,font:f,b:false))
      })
      let args=tab.fields();let _=args.remove("children");let _=args.remove("stroke",default:none)
      block(width:100%,breakable:true,{
        block(width:100%,sticky:true,below:9pt,fig.caption)
        for x in pieces.filter(x=>x.func()!=table){x}
        table(..args,stroke:none,table.header(continuation,table.hline(stroke:.9pt),..head.children,table.hline(stroke:.5pt)),..tab.children.slice(1),table.hline(stroke:.9pt))
      })
    }
  }
  set math.equation(numbering:i=>[(#chapter-num(i))])
  if has("introduction"){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading([引言])};s("introduction")}
  {
    show heading.where(depth:1):it=>{pb();reset();style(it)}
    s("body")
  }
  if has("conclusion"){pb();{
    let section-content = s("conclusion")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 { { set heading(numbering:none); it } } else { it }
      }
    } else { heading([结论],numbering:none); section-content }
  }}
  if has("bibliography"){
    heading([参考文献],numbering:none)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:6.5pt,spacing:9.5pt)
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:6.5pt,entry-spacing:9.5pt)
    for e in slots.bib_entries{
      block(width:100%,breakable:false,above:3pt,below:0pt,{
        let entry=grid(columns:(auto,1fr),column-gutter:.55em,e.label,e.body)
        if e.at("target",default:none)==none{entry}else{[#entry#label(e.target)]}
      })
    }
  }
  if has("appendix"){
    pb();heading([附录],numbering:none);counter(heading).update(0);reset()
    {
      set heading(numbering:"A.1")
      let ap(i)=numbering("A-1",calc.max(1,counter(heading).get().first()),i)
      show figure.where(kind:image):set figure(numbering:ap)
      show figure.where(kind:table):set figure(numbering:ap)
      set math.equation(numbering:i=>[(#ap(i))])
      s("appendix")
    }
  }
  if not meta.is_blind{
    if has("acknowledgements"){pb();heading([致谢],numbering:none);s("acknowledgements")}
    if has("vita"){pb();{show heading:it=>block(sticky:true,below:9pt,t(it.body,size:14pt,font:hf,b:true));hidden-title([个人简历])};s("vita")}
    if has("publications"){v(16pt);{show heading:it=>block(sticky:true,below:8pt,t(it.body,size:14pt,font:hf,b:true));hidden-title([在学期间的研究成果及发表的学术论文])};s("publications")}
  }
}
