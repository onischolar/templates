#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let set-blue=rgb("#0070c0")
  let sky=rgb("#548dd4")
  let section-blue(t,en:false,heavy:false,sz:14.1pt)=text(t,font:if en {latin-serif} else {zh-kai},
    size:sz,fill:set-blue,weight:if heavy {"bold"} else {"regular"},top-edge:sz,bottom-edge:0pt)
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:76.2pt,right:76pt,top:59.4pt,bottom:65.3pt),
    background:[
      #place(top+left,image("nsfc-2026-watermark.svg",width:595.5pt,height:842pt,fit:"stretch"))
      #place(top+left,dx:60pt,dy:27pt,image("nsfc-mark.png",width:29.04pt,height:18pt,fit:"stretch"))
    ],
    foreground:context pdf.artifact([
      #place(top+left,dx:219.72pt,dy:29.7pt,text([国家自然科学基金申请书NSFC Grant Proposal],font:zh-serif,size:9.9pt))
      #place(top+left,dx:506.52pt,dy:32.2pt,text([2026版],font:zh-serif,size:9.9pt))
      #place(top+left,dx:60pt,dy:50pt,line(length:475.2pt,stroke:.6pt))
      #place(top+left,dy:784.1pt,block(width:100%,align(center,text(font:zh-serif,size:9pt,[第#counter(page).display("1")页]))))
    ]))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,font:zh-sans,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)

  let aheader(zh,en,hh)=block(width:100%,height:hh,above:0pt,below:0pt,stroke:.5pt,sticky:true,
    inset:(left:if hh>28pt {7.2pt} else {6.12pt},top:if hh>28pt {5.85pt} else {3.5pt}),[
      #text(font:zh-sans,size:14.1pt,[#zh（])#text(font:latin-serif,size:14.1pt,en)#text(font:zh-sans,size:14.1pt,[）])
    ])
  let afield(v0,prompt,hint,base,hy,en:false)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:0pt,{
    let note=block(width:100%,pad(left:if en {42.2pt} else {0pt},align(center,text(hint,font:zh-serif,size:10.4pt,fill:sky))))
    if not has(v0) {place(top+left,dy:hy,note)}
    grid(columns:(1fr,0pt),gutter:0pt,
      pad(left:6.12pt,right:6.12pt,top:2pt,bottom:9pt,{
        set text(font:if en {latin-serif} else {zh-serif},size:12pt)
        prompt
        if has(v0) {v(4pt);v0;v(8pt);note}
      }),box(height:base))
  })
  aheader([中文摘要],[Abstract in Chinese],26.2pt)
  afield(s("abstract"),[（重点阐述本人取得的主要学术成绩，简要陈述拟开展的研究工作。）],
    [建议 400 字以内，含标点符号],210.6pt,40.1pt)
  aheader([英文摘要],[Abstract in English],30.3pt)
  afield(s("abstract-en"),[（In the abstract, you shall focus on the major academic achievements, and briefly#linebreak()describe the research work to be carried out.）],
    [建议 4000 字符以内，含标点符号],449.95pt,248.85pt,en:true)

  set page(paper:"a4",margin:(left:90pt,right:67.4pt,top:52pt,bottom:58pt))
  let narrative(x)={
    set par(first-line-indent:(amount:24pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    x
  }
  let fixed(t,dx,below,sticky:false)=block(width:100%,above:0pt,below:below,sticky:sticky,pad(left:dx,t))
  fixed([#text(font:zh-sans,size:15.9pt,[报告正文])#text(font:latin-serif,size:15.9pt,weight:"bold",[Main Body of Proposal])],16.8pt,14.8pt,sticky:true)
  fixed(text([参照以下提纲撰写，要求内容翔实、清晰，层次分明，标题突出。],font:zh-kai,size:14.1pt),27.36pt,8pt,sticky:true)
  fixed(text([The proposal shall be written in accordance with the following],font:latin-serif,size:14.1pt),27.36pt,4.26pt,sticky:true)
  fixed(text([outline, with informative content, clear structure, and prominent titles.],font:latin-serif,size:14.1pt),0pt,13.4pt,sticky:true)
  fixed(section-blue([请勿删除或改动下述提纲标题及括号中的文字。]),27.36pt,8.6pt,sticky:true)
  fixed(section-blue([Please do not delete or change the title of the outline and the words in],en:true),27.36pt,4.26pt,sticky:true)
  fixed(section-blue([brackets.],en:true),0pt,16.6pt,sticky:true)
  fixed(section-blue([（一）主要学术成绩（建议不超过4000字）]),48.81pt,4.4pt,sticky:true)
  fixed(section-blue([Major academic achievements(no more than 4000 words)],en:true,heavy:true,sz:12pt),34.2pt,14.87pt,sticky:true)
  fixed(section-blue([着重阐述所取得研究成果的创新性、科学价值及本人贡献等。]),27.84pt,14.65pt,sticky:true)
  fixed(section-blue([In this part,you shall focus on the innovativeness and scientific value of the research],en:true,sz:12pt),23.04pt,3pt,sticky:true)
  fixed(section-blue([results,and your personal contribution.],en:true,sz:12pt),0pt,if has(s("body")) {12pt} else {52.2pt},sticky:has(s("body")))
  if has(s("body")) {block(width:100%,above:0pt,below:14pt,narrative(s("body")))}
  fixed(section-blue([（二）全职回国（来华）后拟开展的研究工作（建议不超过]),41.97pt,9.78pt,sticky:true)
  fixed(section-blue([4000字）]),0pt,14.66pt,sticky:true)
  fixed(section-blue([The research work to be carried out after returning/coming to China full-time(no],en:true,sz:12pt),23.04pt,3pt,sticky:true)
  fixed(section-blue([more than 4000 words)],en:true,sz:12pt),0pt,15.88pt,sticky:true)
  fixed(section-blue([主要阐述全职回国（来华）后主要研究方向和思路、预期目标、]),27.84pt,9.90pt,sticky:true)
  fixed(section-blue([团队和科研条件的支撑情况。]),0pt,14.66pt,sticky:true)
  fixed(section-blue([In this part, you shall mainly expound the main research direction and ideas, expected],en:true,sz:12pt),23.04pt,3pt,sticky:true)
  fixed(section-blue([goals, team and research conditions after returning/coming to China full-time.],en:true,sz:12pt),0pt,12pt,sticky:has(s("future")))
  if has(s("future")) {narrative(s("future"))}
  let refs=s("bibliography")
  if has(refs) {render-bib(refs)}
}
