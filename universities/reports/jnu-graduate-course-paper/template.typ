#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k,d:"")=meta.at(k,default:d)
  let priv(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif+latin-serif
  let mb()=pagebreak(weak:true)
  let line-rule=line(length:100%,stroke:.45pt)
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),numbering:none)
  set document(title:meta.title,author:ns)
  set text(font:face,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:4.1pt,spacing:4.1pt,justify:true)
  let nc(c)={set par(first-line-indent:0pt,justify:false);c}
  let title(c,size:18pt,weight:"bold")=nc(align(center,text(c,size:size,font:face,weight:weight)))
  page(..sheet,header:line-rule,header-ascent:28%,footer:none,{
    v(66pt)
    title([暨 南 大 学],size:36pt)
    v(45pt)
    title([研究生课程论文],size:36pt)
    v(102pt)
    pad(left:28pt,nc(text([论文题目：#meta.title],size:18pt,weight:"bold")))
    v(2fr)
    pad(left:55pt,right:18pt,nc({
      set text(size:15pt,weight:"bold")
      grid(columns:(92pt,1fr),row-gutter:12pt,align:left,
        [学　　院：],priv("school"),
        [学科／专业：],priv("major"),
        [课程名称：],g("course"),
        [学生姓名：],ns.join("、"),
        [学　　号：],priv("student_id"),
        [指导教师：],priv("instructor"),
      )
    }))
    v(1fr)
    title(if priv("date")==""{[年　　月　　日]}else{priv("date")},size:14pt)
    v(18pt)
  })
  let running={
    title(g("short_title",d:meta.title),size:9pt,weight:"regular")
    v(1pt);line-rule
  }
  set page(..sheet,header:running,header-ascent:32%,footer:none)
  if "abstract" in slots or "abstract-en" in slots{
    title(meta.title)
    v(30pt)
    if "abstract" in slots{
      nc([#text([摘　要],weight:"bold")　#slots.abstract])
      v(7pt)
      if meta.keywords_list.len()>0{nc([#text([关键词],weight:"bold")　#meta.keywords_list.join("；")])}
    }
    if "abstract-en" in slots{
      v(15pt)
      if g("title_en")!=""{title(g("title_en"))}
      v(21pt)
      nc([#text([Abstract],weight:"bold")　#slots.at("abstract-en")])
      v(7pt)
      if meta.keywords_en_list.len()>0{nc([#text([Keywords],weight:"bold")　#meta.keywords_en_list.join("; ")])}
    }
    mb()
  }
  set page(..sheet,header:running,header-ascent:32%,footer:context align(right,text(counter(page).display("1"),size:9pt,font:latin-serif)),footer-descent:45%)
  counter(page).update(1)
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let root(n)=n.func()==heading and n.depth==1
  set heading(numbering:"1.1")
  show heading:it=>{
    let d=it.level
    let n=(16pt,15pt,14pt,12pt).at(calc.min(d,4)-1)
    let label=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(.4em)]}
    block(width:100%,sticky:true,above:9pt,below:6pt,nc(text([#label#it.body],size:n,weight:"bold")))
  }
  let pic=figure.where(kind:image)
  let tab=figure.where(kind:table)
  show pic:set figure(supplement:[图])
  show tab:set figure(supplement:[表])
  show tab:set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt)
  show figure.caption:set align(center)
  let chapter=0
  for n in body {
    if root(n){
      if chapter>0{mb()};chapter+=1;counter(pic).update(0);counter(tab).update(0);counter(math.equation).update(0)
      n
    }else{
      let c=calc.max(1,chapter)
      set figure(numbering:x=>[#(c)-#x])
      set math.equation(numbering:x=>[（#(c)-#x）],number-align:right)
      n
    }
  }
  let tail(c)={mb();title(c,size:16pt);v(20pt)}
  if "conclusion" in slots { 
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 {
          { set heading(numbering:none); show heading: hd => tail(hd.body); it }
        } else { it }
      }
    } else { tail([结论]); section-content }
  }
  if slots.bibliography not in (none,[]){tail([参考文献]);render-bib(slots.bibliography,size:12pt,leading:4.1pt,entry-spacing:4.1pt)}
  if not blind{
    mb()
    set page(..sheet,header:running,header-ascent:32%,footer:none)
    nc(text([课程论文成绩评定],size:14pt,weight:"bold"))
    block(stroke:.6pt,width:100%,height:auto,inset:8pt,{
      nc([教师评语：])
      slots.at("evaluation",default:[])
      v(107pt)
      nc(align(center,[评定分数：#priv("grade")]))
      v(61pt)
      nc(align(center,[教师签字：　　　　　]))
      v(56pt)
      nc(align(center,[年　　　月　　　日]))
      v(32pt)
    })
  }
}
