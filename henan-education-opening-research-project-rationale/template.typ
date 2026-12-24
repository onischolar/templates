#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  let s(k) = slots.at(k, default: [])
  let g(k) = meta.at(k, default: "")
  let face = latin-serif.slice(0,2) + zh-serif
  let black = latin-serif.slice(0,2) + zh-sans
  let kai = latin-serif.slice(0,2) + zh-kai
  let fang = latin-serif.slice(0,2) + zh-fangsong
  let project = if g("project_title") in ("", none) { meta.title } else { g("project_title") }
  set document(title: project, author: ())
  set page(paper:"a4", margin:(left:75.1pt, right:66.58pt, top:96.4pt, bottom:81pt), header:none, footer:none, numbering:none)
  set text(font:face, lang:"zh", size:10.5pt, top-edge:10.5pt, bottom-edge:0pt, overhang:false)
  set par(leading:7.5pt, spacing:7.5pt, first-line-indent:0pt, justify:false)
  set heading(numbering:none)
  set table(align:left+top)
  show heading:set block(sticky:true)
  show heading:set text(size:10.5pt, weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let rawline(t)=block(above:0pt,below:0pt,t)
  let fixed(font,sz,t)=text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,t)
  let title(t)=block(width:100%,above:0pt,below:0pt,align(center, move(dx:-4.26pt,text(weight:"bold", fixed(face,22pt,t)))))
  v(22.2pt)
  rawline(pad(left:1.55pt,fixed(black,16pt,[附件 2])))
  v(30.85pt)
  title([2027 年河南省教育对外开放研究课题])
  v(18.4pt)
  title([论证活页])
  v(8.3pt)
  let fit(c,w,font) = context {
    let sized = fixed(font,12pt,c)
    let width = measure(box(sized),width:1000pt).width
    if width>w {box(text(tracking:(w - width - 0.6pt)/36,sized))} else {box(sized)}
  }
  let preprint=(
    [#h(24pt)1．本课题研究现状述评，选题的价值和意义。2．本课题研究的主要内容、基本观],
    [点、研究思路、研究方法、创新之处。3．预期成果、前期相关研究成果和主要参考文献。],
    [（限4000字）],
  )
  let body = {
    for (i,t) in preprint.enumerate() {
      if i>0 {v(10.05pt)}
      rawline(fit(t,442.6pt,fang))
    }
    for (k,label) in (("basis",[研究现状与选题意义]),("body",[研究内容与方法]),("outcomes",[预期成果])) {
      context if measure(block(width:442.6pt,above:0pt,below:0pt,s(k))).height>.1pt {
        v(7.5pt,weak:true)
        heading(label)
        rawline(s(k))
      }
    }
    for (k,label) in (("leader_outputs",[课题负责人前期成果]),("team_outputs",[课题参加者前期成果])) {
      let values = g(k).split("\n").map(v=>v.replace("｜","|").split("|").map(str.trim)).filter(v=>v.len()==4 and v.all(x=>x!=""))
      if values.len()>0 {
        heading(label)
        for result in values { rawline(result.join("；")); v(7.5pt,weak:true) }
      }
    }
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      heading([主要参考文献])
      render-bib(slots.bibliography,size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
    }
  }
  let cellbody=context {
    let h0=measure(block(width:442.6pt, above:0pt, below:0pt, body)).height
    rawline(body)
    if h0 < 311.3pt { v(311.3pt-h0) }
  }
  rawline(table(columns:(1fr,),stroke:.5pt, inset:0pt,
    table.cell(align:left+top,inset:(x:5.5pt,top:8.95pt,bottom:7.75pt),
      rawline([#fixed(kai,12pt,text(stroke:.16pt)[课题名称：])#fixed(face,12pt,project)])),
    table.cell(align:left+top,breakable:true,inset:(x:5.5pt,top:5.9pt,bottom:10.6pt),cellbody)
  ))
  v(3.9pt)
  rawline(pad(left:1.55pt,block(breakable:false,above:0pt,below:0pt,{
    let b(c) = text(stroke:.16pt,c)
    let note = (
      [说明：],
      [#b([1. 活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。])],
      [2. 课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、],
      [成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#b([不得填写作者])],
      [#b([姓名、单位、刊物或出版社名称、发表时间或刊期])等。与本课题无关的成果、承担的各],
      [类项目等不能作为前期成果填写。课题负责人和参加者的成果分开填写。成果名称、成],
      [果形式等须与《申请书》一致。申请人的前期成果不列入参考文献。],
      [3. 本表须用 A4 纸双面印制，一般为 4 个 A4 版面。请用合适的字体字号（如 5 号楷体或],
      [宋体）和行距排版。],
    )
    for (i,t) in note.enumerate() {
      if i>0 {v(6pt)}
      rawline(fit(t,450pt,kai))
    }
  })))
}
