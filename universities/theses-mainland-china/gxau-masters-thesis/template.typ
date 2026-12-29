
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.at("is_blind", default: false)
  let names = if blind { () } else { meta.authors.map(a=>a.name) }
  let get(k) = meta.at(k, default:"")
  let pv(k) = if blind { "" } else { get(k) }
  let use(k) = { let x = slots.at(k, default: []); if x == none { [] } else { x } }
  set document(title: meta.title, author: names)
  set page(paper:"a4", margin:(x:56.8pt,y:56.8pt), header:none, footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7.8pt,spacing:7.8pt,justify:true,first-line-indent:(amount:2em,all:true))
  show figure.where(kind:image):set block(above:19.8pt,below:19.8pt)
  show figure.where(kind:image):f=>{
    show grid:g=>block(breakable:false,sticky:true,g)
    f
  }
  let next()=pagebreak(weak:true)
  let central(c,s:15pt)=block(width:100%,above:0pt,below:14.25pt,sticky:true,align(center,text(font:zh-sans,size:s,weight:"bold",c)))
  let folio(fmt)=context text(size:10.5pt, counter(page).display(fmt))
  let equivalent = get("track")=="equivalent"
  let degree = if equivalent { [同等学力人员申请硕士学位论文] } else { [硕士研究生学位论文] }
  {
    set par(first-line-indent:0pt, justify:false)
    place(top+left,dx:384.75pt,dy:1.65pt,image("emblem.png",alt:"广西艺术学院校徽",width:112.5pt,height:110.25pt))
    place(top+left,dx:62pt,dy:112pt,image("wordmark.png",alt:"广西艺术学院校名",width:314.65pt,height:63.4pt))
    v(198pt)
    move(dx:-20pt, block(width:520pt,text(font:zh-sans,size:36pt,weight:"bold",degree)))
    v(48pt)
    align(center,block(width:475pt,text(font:zh-kai,size:26pt,meta.title)))
    v(54pt)
    for (k, val) in (("所 在 院 所 ：",get("school")),("学 科 / 领 域 ：",get("discipline")),("研 究 方 向 ：",get("research_direction")),("年　　　级 ：",get("cohort")),("学　　　号 ：",pv("student_id")),("研 究 生 姓 名 ：",names.join("、")),("指 导 教 师 ：",pv("supervisor")),("完 成 日 期 ：",get("completion_date"))) {
      pad(left:94.1pt, grid(columns:(127pt,1fr),text(size:16pt,k),text(size:16pt,val)))
      v(7.4pt)
    }
  }
  next()
  {
    set par(first-line-indent:0pt,justify:false)
    v(119pt); central(meta.title,s:22pt);v(43pt)
    for (k,val) in (("申 请 人：",names.join("、")),("指导教师：",pv("supervisor"))) {
      pad(left:142.2pt,text(size:16pt,k+val));v(28.1pt)
    }
    v(73pt);central([论文答辩委员会],s:22pt);v(24pt)
    for (k,val) in (("主席：",pv("chair")),("委员：",pv("committee"))) {
      pad(left:108.7pt,text(size:16pt,k+val));v(28.1pt)
    }
  }
  set heading(numbering:(..nn)=>{
    let n=nn.pos()
    if n.len()==1 {[第#numbering("一",n.at(0))章]}
    else if n.len()==2 {[第#numbering("一",n.at(1))节]}
    else if n.len()==3 {numbering("一、",n.at(2))}
    else {[（#numbering("一",n.at(-1))）]}
  })
  show heading: it=>block(width:100%,above:19.8pt,below:14.7pt,sticky:true,align(if it.level<=2{center}else{left},text(font:zh-sans,size:if it.level==1{15pt}else if it.level==2{14pt}else{12pt},weight:"bold",[
    #if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()));h(.9em)}
    #it.body
  ])))
  let indexed(c) = heading(level:1,numbering:none,outlined:true,c)
  context if query(heading.where(outlined:true)).len()>0{
    next();central([目　录]);outline(title:none,depth:4)
  }
  if use("abstract")!=[] or use("abstract-en")!=[] {
    next()
    {
      set page(margin:(x:90.1pt,y:72pt),header:none,footer:align(center,folio("I")))
      counter(page).update(1)
      set par(leading:34.8pt,spacing:34.8pt)
      if use("abstract")!=[] {
        indexed([中文提要]);use("abstract")
        if meta.keywords_list.len()>0 {v(12pt);text(weight:"bold")[关键词：];meta.keywords_list.join("；");parbreak()}
      }
      if use("abstract-en")!=[] {
        if use("abstract")!=[] {next()}
        set text(font:latin-serif,size:10.5pt,lang:"en")
        indexed([Abstract]);use("abstract-en")
        if meta.keywords_en_list.len()>0 {v(12pt);text(weight:"bold")[Keywords: ];meta.keywords_en_list.join("; ")}
      }
    }
  }
  next()
  {
    set page(margin:(x:56.8pt,top:90pt,bottom:56.8pt),footer:align(center,folio("1")))
    set par(leading:34.8pt,spacing:34.8pt)
    counter(page).update(1)
    slots.body
    if slots.bib_entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      next();indexed([参考文献])
      {set par(first-line-indent:0pt,hanging-indent:20pt,leading:7.8pt,spacing:7.8pt); slots.at("bib_manual", default: none)}
      if slots.bib_entries.len()>0 {oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:20pt,leading:7.8pt,entry-spacing:7.8pt)}
    }
  }
  if not blind and use("acknowledgements") != [] {next();indexed([致　谢]);use("acknowledgements")}
  if use("appendix") != [] {next();indexed([附　件]);use("appendix")}
  if not blind and use("publications") != [] {next();indexed([读硕期间发表的论文目录]);use("publications")}
  if not blind {
    next();set page(margin:(x:73.8pt,y:72pt),header:none,footer:none)
    set text(size:14pt)
    set par(leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true))
    central([广西艺术学院学位论文独创性声明],s:18pt)
    v(36pt)
    [本人郑重声明：所提交的学位论文是本人在导师的指导下进行研究工作及取得的成果。除文中已经注明引用的内容外，本论文不含任何其它个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人承担本声明的法律责任。]
    v(33pt);[学位论文作者签名：　　　　　　　　　年　月　日]
    v(102pt);central([广西艺术学院学位论文版权使用授权声明],s:18pt);v(36pt)
    [本人完全了解广西艺术学院有关保留、使用学位论文的规定。学院有权保留本人所送交学位论文的复印件和电子文档，可以采用影印、缩印或其他复制手段保存论文。本人电子文档的内容和纸质论文的内容相一致。除在保密期内的保密论文外，允许论文被查阅和借阅，可以公布（包括刊登）论文的全部或部分内容。论文的公布（包括刊登）授权广西艺术学院研究生处办理。]
    v(20pt);[作者签名：　　　　　　　　日期：　年　月　日];parbreak();[导师签名：　　　　　　　　日期：　年　月　日]
  }
}
