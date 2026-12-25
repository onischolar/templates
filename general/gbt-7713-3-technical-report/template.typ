#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let safe(k)=if blind{""}else{g(k)}
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(left:28mm,right:28mm,top:25mm,bottom:25mm))
  let next()=pagebreak(weak:true)
  let ctr(c,n:16pt,f:zh-sans,w:"bold")=align(center,text(c,size:n,font:f,weight:w))
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false);c})
  let leaf(c)=page(..base,header:none,footer:none,numbering:none,c)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let has-head=nodes(slots.body).any(c=>c.func()==heading)
  let folio(n)=context ctr(counter(page).display(n),n:10.5pt,f:latin-serif,w:"regular")
  let sec(t)=heading(t,numbering:none)
  let mk=.65pt
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:4.5pt,spacing:4.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    leaf({
      block(width:100%,height:100%,stroke:mk,inset:8pt,{
        set text(font:face,size:14pt)
        txt(grid(columns:(1fr,1fr),safe("report_id"),align(right,[#g("security") #if g("duration")!=""{[★ #g("duration")]}])))
        if g("issue_date")!=""{v(5pt);align(right,g("issue_date"))}
        v(1fr);ctr(meta.title,n:22pt)
        if g("volume")!=""{ctr(g("volume"),n:18pt,f:face,w:"regular")}
        if g("subtitle")!=""{ctr(g("subtitle"),n:18pt,f:face,w:"regular")}
        v(14mm)
        if g("title_en")!=""{ctr(g("title_en"),n:18pt,f:latin-serif,w:"regular")}
        if g("volume_en")!=""{ctr(g("volume_en"),n:16pt,f:latin-serif,w:"regular")}
        if g("subtitle_en")!=""{ctr(g("subtitle_en"),n:16pt,f:latin-serif,w:"regular")}
        v(1fr)
        ctr(names.join("、"),n:14pt,f:face,w:"regular");v(8pt)
        ctr(safe("author_unit"),n:14pt,f:face,w:"regular");v(8pt)
        ctr(g("completion_date"),n:14pt,f:face,w:"regular");v(6mm)
      })
    })
    if "inside-cover" in slots{leaf(slots.at("inside-cover"))}
  }
  set page(..base,header:none,footer:folio("I"),footer-descent:8mm,numbering:none)
  counter(page).update(1)
  if g("show_title_page")==true and not blind{
    block(width:100%,height:100%,stroke:mk,inset:8pt,{
      txt(grid(columns:(1fr,1fr),safe("report_id"),align(right,g("security"))))
      v(1fr);ctr([科技报告],n:22pt);v(1fr)
      set text(size:14pt)
      txt(grid(columns:(27mm,1fr),row-gutter:8pt,[报告名称：],meta.title,
        [支持渠道：],safe("support_channel"),[编制单位：],safe("compiled_by"),[编制时间：],g("completion_date")))
      v(26mm)
    });next()
  }
  ctr([辑要页]);v(7mm)
  let report_pages=context str(locate(<report-end>).page())
  table(columns:(1fr,1fr,1fr),stroke:mk,inset:5pt,align:left+top,
    table.cell(colspan:3,txt([1. 题名　#meta.title])),
    table.cell(colspan:3,txt([2. 作者及作者单位　#names.join("、") #safe("author_unit")])),
    txt([3. 科技报告类型、起止日期#linebreak()#g("report_type")]),
    txt([4. 辑要页密级#linebreak()#g("summary_security")]),txt([5. 科技报告密级#linebreak()#g("security")]),
    txt([6. 科技报告编号#linebreak()#safe("report_id")]),txt([7. 完成日期#linebreak()#g("completion_date")]),
    txt([8. 总页数　#report_pages]),
    table.cell(colspan:3,txt([9. 备注　#g("remarks")])),
    table.cell(colspan:3,txt({
      [10. 摘要];parbreak()
      if "abstract" in slots{slots.abstract}
      if meta.keywords_list.len()>0{parbreak();[关键词：#meta.keywords_list.join("；")]}
    })),
    table.cell(colspan:3,txt({
      [11. 支持渠道];parbreak()
      grid(columns:(38mm,1fr),row-gutter:2pt,
       [项目（课题）名称],safe("project_title"),[承担单位],safe("org"),
       [项目（课题）负责人],safe("pi"),[项目（课题）编号],safe("project_id"),
       [立项部门],safe("funding_agency"),[计划名称],safe("plan"))
    })),
    table.cell(colspan:3,txt([12. 联系人　姓名：#safe("contact")　联系方式：#safe("contact_info")])),
  )
  let front(k,t)=if k in slots{
    next();ctr(t);v(8mm);slots.at(k)
  }
  front("preface",[前言])
  if not blind{front("acknowledgements",[致谢])}
  if "abstract-en" in slots{
    next();ctr([Abstract],f:latin-serif);v(8mm)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(8pt);txt([#strong([Keywords]): #meta.keywords_en_list.join("; ")])}
  }
  let intro-content=slots.at("introduction",default:[])
  let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
  let intro-headings=intro-nodes.filter(c=>c.func()==heading and c.depth==1).map(c=>c.body)
  if has-head{
    next()
    ctr([目次])
    v(8mm)
    show outline.entry:it=>{
      if it.element.func()==heading and it.element.numbering==none and it.element.body in intro-headings{
        link(it.element.location(),it.indented(it.prefix(),[#text([0 #it.body()])#h(.2em)#box(width:1fr,it.fill)#it.page()]))
      }else{it}
    }
    outline(title:none,depth:3,indent:1em)
  }
  if g("list_figures")==true{next();ctr([插图清单]);v(8mm);outline(title:none,target:figure.where(kind:image))}
  if g("list_tables")==true{next();ctr([附表清单]);v(8mm);outline(title:none,target:figure.where(kind:table))}
  front("symbols",[符号和缩略语说明])
  next()
  set page(..base,header:none,footer:folio("1"),footer-descent:8mm,numbering:none)
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:hd=>{
    let c=if hd.numbering==none{if hd.body in intro-headings{[0 #hd.body]}else{hd.body}}else{context [#counter(heading).display(hd.numbering)#h(1em)#hd.body]}
    block(above:10pt,below:6pt,sticky:true,width:100%,txt(text(c,font:zh-sans,size:10.5pt,weight:"bold")))
  }
  show figure.caption:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(font:face,size:9pt)
  if "introduction" in slots{
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{for item in intro-nodes{
        if item.func()==heading and item.depth==1{{
          set heading(numbering:none)
          item
        }}else{item}
      }}else{sec([0 引言]);intro-content}
    counter(heading).update(0)
  }
  slots.body
  if "conclusion" in slots { 
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 {
          { set heading(numbering:none); it }
        } else { it }
      }
    } else { sec([结论]); section-content }
  }
  if "recommendations" in slots{sec([建议]);slots.recommendations}
  if slots.bibliography not in (none,[]){sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let ids=xs.enumerate().filter(((_,c))=>c.func()==heading and c.depth==1).map(((i,_))=>i)
    let emit(a,n)={
      next()
      let alpha=numbering("A",n)
      let own(i)=alpha+str(i)
      let app-heading(..nums)={
        let v=nums.pos()
        if v.len()<=1{alpha}else{alpha+numbering("1.1",..v.slice(1))}
      }
      counter(heading).update(0)
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation.where(block:true)).update(0)
      show figure.where(kind:image):set figure(numbering:own)
      show figure.where(kind:table):set figure(numbering:own)
      show math.equation.where(block:true):set math.equation(numbering:i=>"("+own(i)+")")
      set heading(numbering:app-heading)
      show heading.where(level:1):hd=>{
        ctr([附录#alpha],n:10.5pt)
        if hd.body!=[]{ctr(hd.body,n:10.5pt)}
        v(8pt)
      }
      if not a.any(c=>c.func()==heading and c.depth==1){ctr([附录#alpha],n:10.5pt)}
      for c in a{c}
    }
    if ids.len()==0{emit(xs,1)}else{
      for (i,k) in ids.enumerate(){emit(xs.slice(if i==0{0}else{k},ids.at(i+1,default:xs.len())),i+1)}
    }
  }
  if "index" in slots{next();sec([索引]);slots.index}
  if not blind{
    if "distribution" in slots{next();sec([发行列表]);slots.distribution}
    if "back-cover" in slots{leaf(slots.at("back-cover"))}
  }
  [#metadata(none)<report-end>]
}
