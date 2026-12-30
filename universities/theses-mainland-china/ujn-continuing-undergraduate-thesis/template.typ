
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let humanities=g("humanities")==true
  let design=g("design_report")==true
  let attachments=g("attachments_only")==true and not blind
  let title=if design{[毕业设计]}else{[毕业论文]}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm))
  let face=(..latin-serif,..zh-serif);let heading-face=(..latin-serif,..zh-sans)
  let new()=pagebreak(weak:true)
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(c)=c.func()==heading and c.depth==1
  let bs=kids(slots.body)
  let fmt(c,n:12pt,f:face,b:false)=text(c,font:f,size:n,weight:if b{"bold"}else{"regular"})
  let ctr(c,n:15pt,f:heading-face,b:true)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:n * .25,spacing:n * .25)
    fmt(c,n:n,f:f,b:b)
  }))
  let folio=context align(center,fmt(counter(page).display("1"),n:10.5pt,f:latin-serif))
  let cover-art=if attachments{p("attachment_cover_pdf")}else{p("cover_pdf")}
  let roman(..tokens)={
    let ns=tokens.pos();let k=ns.last()
    if not humanities{numbering("1.1",..ns)}
    else if ns.len()==1{[#numbering("一",k)、]}
    else if ns.len()==2{[（#numbering("一",k)）]}
    else if ns.len()==3{[#k.]}
    else{[（#k）]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:(amount:2em,all:true),justify:true)
  if cover-art!=""{oni-embed-pdf-pages(cover-art,pages:(1,))}
  else{
    page(..paper,header:none,footer:none,numbering:none,{
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      v(28mm);ctr([济南大学成人高等教育本科],n:16pt,f:zh-serif,b:false)
      v(5mm);ctr(if attachments{[#title 附件]}else{title},n:16pt,f:zh-serif,b:false)
      v(17mm);ctr(meta.title,n:16pt,f:zh-serif,b:false)
      if g("subtitle")!=""{v(4pt);ctr(g("subtitle"),n:16pt,f:zh-serif,b:false)}
      v(1fr)
      let rows=(([学院：],g("college")),([专业：],g("major")),([班级：],p("class_name")),
        ([学生姓名：],names.join("、")),([学号：],p("student_id")),([导师姓名：],p("advisor")),([提交日期：],g("date")))
      align(center,block(width:113mm,grid(columns:(36mm,1fr),column-gutter:3mm,row-gutter:8pt,
        align:left+horizon,..rows.map(((key,value))=>(fmt(key,n:16pt),fmt(value,n:16pt))).flatten())))
      v(32mm)
    })
  }
  if not blind and not attachments{
    if p("evaluation_pdf")!=""{oni-embed-pdf-pages(p("evaluation_pdf"),pages:(1,))}
    else{page(..paper,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      v(15mm);ctr([毕业论文评语]);v(13mm)
      let info=(([姓　　名],names.join("、")),([班　　级],p("class_name")),([学　　号],p("student_id")),
        ([题　　目],meta.title),([正文字数],g("body_word_count")))
      table(columns:(34mm,1fr),align:left+horizon,stroke:.6pt,inset:(x:5pt,y:6pt),
        ..info.map(((k,v))=>(fmt(k),fmt(v))).flatten(),
        [指导教师评语],block(height:65mm,[]))
    })}
  }
  set page(..paper,header:none,footer:folio,footer-descent:9mm,numbering:none)
  counter(page).update(1)
  set heading(numbering:roman)
  show heading:hd=>context{
    let d=hd.level
    let n=(15pt,14pt,12pt,12pt).at(d - 1,default:12pt)
    let printed=if hd.numbering==none{hd.body}else{[#counter(heading).display(hd.numbering)#h(.5em)#hd.body]}
    set par(first-line-indent:0pt,leading:n * .25,spacing:n * .25,justify:false)
    block(width:100%,sticky:true,above:n * .5,below:n * .5,
      if d==1{align(center,fmt(printed,n:n,f:heading-face,b:true))}
      else{pad(left:if d>=3{2em}else{0pt},fmt(printed,n:n,f:heading-face,b:true))})
  }
  let sec(t,outline:true,source:none)=preserve-heading(source,heading(t,numbering:none,outlined:outline))
  let contents()={
    ctr([目　录])
    show outline.entry:it=>{
      let loc=it.element.location()
      link(loc,it.indented(if it.prefix()!=none{[#it.prefix()#h(.5em)]},[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering("1",..counter(page).at(loc))
      ]))
    }
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    outline(title:none,depth:4,indent:2em)
  }
  if attachments{
    let cols=(("task-sheet",[任务书]),("research-proposal",[设计方案（开题报告）]),("translation",[外文翻译]),("supervisor-comments",[指导教师评语]),("review-comments",[评阅人评语]),("defense-group-comments",[答辩小组评语]),("defense-committee-opinion",[答辩委员会意见]))
    let present=cols.filter(((id,lab))=>slots.at(id,default:none) not in (none,[]))
    if present.len()>0{
      contents()
      for (id,lab) in present{new();sec(lab);slots.at(id)}
    }else{slots.body}
  }else{
  if not blind and ("task-sheet","research-proposal","translation","supervisor-comments","review-comments","defense-group-comments","defense-committee-opinion").any(k=>slots.at(k,default:none) not in (none,[],[ ])) {block(width:100%,above:6pt,below:6pt,[已填写的附件材料需单独导出；请选择“仅附件”输出。])}
  if "abstract" in slots{
    ctr([摘　要]);v(8pt);slots.abstract
    if meta.keywords_list.len()>0{v(8pt);align(left,block({set par(first-line-indent:0pt);[#strong([关键词：])#meta.keywords_list.join("；")]}))}
    new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    ctr([Abstract],f:latin-serif);v(8pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{
      let ks=meta.keywords_en_list.map(k=>{let a=k.clusters();if a.len()==0{""}else{upper(a.first())+a.slice(1).join()}})
      v(8pt);align(left,block({set par(first-line-indent:0pt);[#strong([Keywords: ])#ks.join("; ")]}))
    }
    new()
  }
  if bs.any(chapter){contents();new()}
  counter(page).update(1)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):fg=>{
    align(center,fg)
  }
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:it=>{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,justify:false)
    let h=it.children.at(0,default:none)
    if h!=none and h.func()==table.header and not it.children.any(c=>c.func()==table.hline){
      table(columns:(1fr,)*h.children.len(),table.header(table.hline(stroke:.9pt),..h.children,table.hline(stroke:.5pt)),
        ..it.children.slice(1),table.hline(stroke:.9pt))
    }else{it}
  }
  set footnote(numbering:"(1)")
  show footnote.entry:set text(size:10.5pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let of(k)=figure.where(kind:k)
  let layout(cs,prefix:"",app:false)={
    if prefix!=""{
      for k in (image,table){counter(of(k)).update(0)}
      counter(math.equation.where(block:true)).update(0)
    }
    let label(n)=if prefix==""{str(n)}else if app{prefix+str(n)}else{prefix+"."+str(n)}
    show figure.where(kind:image):set figure(numbering:label)
    show figure.where(kind:table):set figure(numbering:label)
    set math.equation(numbering:n=>"("+label(n)+")")
    cs.join()
  }
  let indices(cs)=cs.enumerate().filter(((_,c))=>chapter(c)).map(((i,_))=>i)
  let ix=indices(bs)
  if ix.len()==0{layout(bs)}else{
    for b in bs.slice(0,ix.first()){b}
    for (a,i) in ix.enumerate(){
      if a>0{new()}
      layout(bs.slice(i,ix.at(a+1,default:bs.len())),prefix:if g("chapter_numbers")==true{str(a+1)}else{""})
    }
  }
  if slots.bibliography not in (none,[]){
    new();sec([参考文献])
    set text(size:10.5pt);set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
    render-bib(slots.at("bib_manual", default: none),leading:2.6pt,entry-spacing:2.6pt)
    if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,leading:2.6pt,entry-spacing:2.6pt)}
  }
  if not blind and slots.at("acknowledgements",default:none) not in (none,[]){
    new();sec([致　谢]);slots.acknowledgements
  }
  if slots.at("appendix",default:none) not in (none,[]){
    let cs=kids(slots.appendix);let ai=indices(cs)
    if ai.len()==0{new();sec([附录 A]);layout(cs,prefix:"A",app:true)}
    else{
      for (a,i) in ai.enumerate(){
        let prefix=numbering("A",a+1)
        new()
        let intro=if a==0 and i>0{cs.slice(0,i)}else{()}
        let anchor=intro.last(default:none)
        let anchored=anchor!=none and anchor.func()==(context {}).func()
        if anchored{anchor}
        sec([附录 #prefix#h(.5em)#text(size:0pt)[ ]#cs.at(i).body],source:cs.at(i))
        for q in (if anchored{intro.slice(0,-1)}else{intro}){q}
        counter(heading).update((a+1,0))
        set heading(numbering:(..ns)=>numbering("A.1",..ns.pos()))
        layout(cs.slice(i+1,ai.at(a+1,default:cs.len())),prefix:prefix,app:true)
      }
    }
  }
  }
}
