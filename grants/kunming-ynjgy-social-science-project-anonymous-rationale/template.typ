#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let song=latin-serif.slice(0,2)+zh-serif
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let title=g("title")
  let has-bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let filled=measure(block(width:415.3pt,s("body"))).height>0.1pt or has-bib
  set document(title:if title in ("",none){"昆明市社科联科研项目匿名评审活页"}else{title},author:())
  set page(paper:"a4",margin:72pt,header:none,footer:none,numbering:none)
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top,stroke:.5pt,inset:0pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let marker(t)=block(above:0pt,below:0pt,inset:(left:18.1pt),text(t,size:12pt))
  let fixed(t,h,a:center+horizon)=block(width:100%,height:h,above:0pt,below:0pt,align(a,t))
  let cell(t,a:left+top)=table.cell(align:a,inset:(left:5.5pt,right:5.5pt,top:4pt,bottom:7pt),t)
  let cap=[课题研究设计提要：研究的基本思路、主要内容（目的、理论及实践意义、方向、重点、难点、创新点等）及课题的预期效益，2000-3000 字]
  v(6.9pt);marker([活页 1]);v(23.6pt)
  pad(left:12.6pt,{
    align(left,table(columns:(59.5pt,366.6pt),
      table.cell(inset:(left:5.5pt),fixed(strong([课题名称]),38.6pt,a:left+horizon)),cell(if title==none{[]}else{title},a:left+horizon)))
    block(width:426.1pt,height:80.7pt,above:0pt,below:0pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt),
      inset:(x:5.5pt),align(center+horizon,{set par(leading:30.2pt,spacing:30.2pt);cap}))
    block(width:426.1pt,height:if filled{auto}else{463pt},breakable:filled,above:0pt,below:0pt,
      stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.4pt,y:6pt),{
        set par(first-line-indent:(amount:24pt,all:true));s("body")
        if has-bib {
          heading([参考文献],level:1,numbering:none,outlined:false)
          render-bib(s("bibliography"),size:12pt,leading:8pt)
        }
      })
    let results=table(columns:(69.2pt,77.95pt,278.95pt),
      table.header(repeat:true,
        fixed([完成时间],34pt),fixed([阶段成果],34pt),
        table.cell(inset:(left:5.4pt),fixed([最终成果（智库专项必须包括研究报告及咨询报告）],34pt,a:left+horizon))),
      cell(if g("completion") in ("",none){box(height:16pt)}else{str(g("completion"))},a:center+horizon),
      cell(s("stage-outcomes")),cell(s("outcomes")))
    align(left,block(width:426.1pt,breakable:measure(block(width:426.1pt,results)).height>640pt,above:0pt,below:0pt,results))
  })
  pagebreak()
  v(6.9pt);marker([活页 2]);v(23.6pt)
  let budget(tbl,cols,data,last:false)=table(columns:cols,
    table.header(repeat:true,
      table.cell(colspan:3,fixed(tbl,32pt)),
      fixed([预算科目],32pt),fixed([开支具体项目],32pt),fixed([预算金额],32pt)),
    ..data.map(((cat,k,h))=>{
      let q=g(k)
      let pair=if q in ("",none){()}else{str(q).replace("｜","|").split("|")}
      (fixed(cat,h),cell(pair.at(0,default:"")),cell(pair.at(1,default:""),a:center+horizon))
    }).flatten(),
    ..(if last{(fixed([总　额],60.95pt),table.cell(colspan:2,align:center+horizon,inset:4pt,if g("total")==none{[]}else{str(g("total"))}))}else{()}))
  budget([经费预算（一）],(108pt,270pt,72pt),(
    ([1、资料费],"materials",39.55pt),([2、调研差旅费],"travel",47.3pt),
    ([3、会议费],"meetings",48.75pt),([4、计算机使用费],"computing",51.4pt)))
  v(13pt)
  budget([经费预算（二）],(144pt,234pt,72pt),(
    ([5、印刷补助费],"printing",54.4pt),([6、成果鉴定费],"evaluation",56.6pt),
    ([7、课题资助经费管理费],"management",63.05pt),([8、稿酬及劳务费],"labour",63.25pt)),last:true)
}
