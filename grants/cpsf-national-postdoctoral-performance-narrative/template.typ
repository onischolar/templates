#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let body=slots.at("body",default:[])
  let bibs=slots.at("bibliography",default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let blank=not (has(body) or has(bibs))
  let adjustment=meta.at("section",default:"summary")=="adjustment"
  let adjusted=meta.at("adjusted",default:"unset")
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:if adjustment {71.25pt}else{70.1pt},right:if adjustment {71.25pt}else{66.6pt},top:72.36pt,bottom:84pt),
    foreground:place(top+left,dy:777.6pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first()+(if adjustment {8}else{10})))))))
  set text(font:zh-fangsong,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:5pt,below:5pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let prose(c)={
    set par(first-line-indent: (amount: 24pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  let narrative={
    if has(body) {prose(body)}
    if has(bibs) {render-bib(bibs)}
  }
  let prompt-line(v,y)=block(width:100%,height:y,above:0pt,below:0pt,text(v))
  if adjustment {
    block(width:100%,height:31.55pt,above:0pt,below:0pt,sticky:true,
      pad(left:18.6pt,top:8.3pt,text(font:zh-kai,size:12pt,weight:"bold")[三、获国资计划资助期间研究计划调整情况]))
    let mark(selected)=box(width:13.2pt,height:12pt,baseline:0pt,[
      #place(dx:0pt,dy:2.1pt,rect(width:7pt,height:7pt,stroke:.6pt))
      #if selected {place(dx:1pt,dy:6.6pt,line(end:(2pt,2pt),stroke:.8pt)); place(dx:3pt,dy:8.6pt,line(end:(4pt,-5pt),stroke:.8pt))}
    ])
    let choice=[#mark(adjusted=="yes")是#h(12pt)#mark(adjusted=="no")否]
    block(width:100%,above:0pt,below:0pt,sticky:true,[
      #table(
        columns:(73.9pt,1fr),rows:(63.15pt,),inset:0pt,stroke:.72pt,
        align:(center+horizon,left+horizon),
        move(dy:-1.65pt,[获国资计划资#linebreak()助期间研究计#linebreak()划是否存在调#linebreak()整]),
        pad(left:12.25pt,move(dy:-1.65pt,choice)),
      )
    ])
    block(width:100%,height:if blank {590.6pt}else{auto},above:0pt,below:0pt,breakable:not blank,
      stroke:(left:.72pt,right:.72pt,bottom:.72pt),[
        #place(dx:1pt,dy:if blank {272.04pt}else{.55pt},block(width:72pt,align(center,[
          资助期间研究#linebreak()计划调整情况#linebreak()说明
        ])))
        #pad(left:73.9pt,block(width:100%,height:if blank {590.6pt}else{auto},above:0pt,below:0pt,breakable:not blank,
          stroke:(left:.72pt),inset:(left:.25pt,right:8pt,top:.55pt,bottom:6pt),[
            #pad(left:6pt,prompt-line([（限 2000 字，如无调整无需填写）],21pt))
            #pad(left:4.75pt, narrative)
          ]))
      ])
  } else {
    block(width:100%,height:34.3pt,above:0pt,below:0pt,sticky:true,inset:(left:14.5pt,right:8.5pt,top:12pt,bottom:0pt),stroke:.72pt,
      [（二）获国资计划资助期间科研业绩工作总结])
    block(width:100%,height:if blank {215.75pt}else{auto},above:0pt,below:0pt,breakable:not blank,
      stroke:(left:.72pt,right:.72pt,bottom:.72pt),inset:(x:8.5pt,top:8.85pt,bottom:6pt),[
        #pad(left:6pt,prompt-line([（请从研究计划执行情况、研究成果的创新性、研究成果的科学意义、研究成果的应],16pt))
        #prompt-line([用和前景等方面对获国资计划资助期间取得的科研业绩情况进行总结。限 2000 字）],21pt)
        #narrative
      ])
  }
}
