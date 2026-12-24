#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:435.8pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=446.6pt
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:77.15pt,right:71.53pt,top:105.15pt,bottom:116pt),header:none,footer:context {
    let n=counter(page).get().first()
    let a=if calc.rem(n,2)==1{left}else{right}
    align(a,move(dx:if a==left{12.75pt}else{-12.75pt},dy:-14.9pt,text(font:latin-serif,size:14pt,top-edge:14pt,[— #n —])))
  })
  set text(font:fang,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  set table(align:left+top)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:3.6pt,below:3.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:435.8pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let g(k)=meta.at(k,default:"")
  let val(k)={let v=g(k);if v in ("",none){[]}else{str(v)}}
  let category=g("project_category")
  let level=g("project_level")
  let picks(options,selection)={
    for (i,k) in options.enumerate(){
      if i>0 {h(30pt)}
      [#k（#if selection==k{[√]}else{h(12pt)}）]
    }
  }
  let header(kind)=text(font:hei,size:14pt,top-edge:14pt,kind)
  let cols=(47.55pt,72.7pt,42.55pt,56.7pt,56.7pt,56.7pt,35.7pt,36.8pt,41.2pt)
  let descriptors=([主持人#linebreak()职称与职务],[总人#linebreak()数],[高级职#linebreak()称人数],[中级职#linebreak()称人数],[初级职#linebreak()称人数],[博士],[硕士],[参加#linebreak()单位#linebreak()数])
  let numbers=("lead_rank","team_count","senior_count","mid_count","junior_count","doctor_count","master_count","organization_count")
  let leftfield(body)=table.cell(colspan:2,align:center+horizon,body)
  let rightfield(body)=table.cell(colspan:7,align:left+horizon,body)
  let h-title=calc.max(31pt,measure(block(width:315.6pt,title)).height+10pt)
  let base=table(columns:cols,rows:(31pt,h-title,31pt,31pt,51.15pt,34pt),stroke:.5pt,
    inset:(x:5.4pt,top:1pt,bottom:8pt),align:center+horizon,
    table.cell(colspan:9,align:left+horizon,header([一、基本信息])),
    leftfield([项目名称]),rightfield(title),
    leftfield([项目类别]),rightfield(pad(left:48pt)[#picks(("中职","高职","社区教育"),category)]),
    leftfield([项目级别]),rightfield(pad(left:48pt)[#picks(("重点","一般"),level)]),
    table.cell(rowspan:2,[课题组#linebreak()成员]),
    ..descriptors,
    ..numbers.enumerate().map(((i,k))=>table.cell(align:if i==0{left+top}else{center+horizon},val(k))),
  )
  let section-title(name,top:false)=block(width:W,height:27.95pt,above:0pt,below:0pt,sticky:true,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:if top{.5pt}else{none}),inset:(x:5.4pt),align(left+horizon,header(name)))
  let frame(k,prompt,height,with-bib:false)={
    let filled=has(k) or (with-bib and refs)
    block(width:W,height:if filled{auto}else{height},above:0pt,below:0pt,breakable:filled,
      stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:none),inset:(x:5.4pt,top:2.2pt,bottom:6pt),{
        if filled{
          if k in ("timeline","support"){block(sticky:true,above:0pt,below:3.6pt,prompt)}
          get(k)
          if with-bib and refs{
            block(sticky:true,above:3.6pt,below:3.6pt,strong[参考文献])
            render-bib(get("bibliography"),size:12pt,leading:3.6pt)
          }
        }else{prompt}
      })
  }
  let chunk(label,k,prompt,h,top:false,with-bib:false)={
    section-title(label,top:top)
    frame(k,prompt,h,with-bib:with-bib)
  }
  v(23.15pt)
  block(width:W,above:0pt,below:0pt,pad(left:2.2pt,text(size:16pt,top-edge:16pt)[附件2]))
  v(29pt)
  block(width:W,above:0pt,below:0pt,align(center,[
    #set text(font:hei,size:22pt,top-edge:22pt)
    #set par(leading:13pt,spacing:13pt)
    2026 年度广西职业教育教学改革研究项目#linebreak()
    论证活页
  ]))
  v(46pt)
  block(width:W,above:0pt,below:0pt,inset:(left:2.2pt),pad(right:-12pt,move(dy:-5.8pt,{
    set par(leading:3.6pt,spacing:3.6pt)
    [#h(24pt)注：活页中不得出现课题组成员、论文作者、获奖者姓名及所在单位名称等信息，#linebreak()
    统一用×××、××××××代表。否则，一律不得进入评审程序。]
  })))
  v(-2.1pt)
  block(width:W,above:0pt,below:0pt,sticky:true,breakable:false,base)
  chunk([二、项目依据（限3000字以内）],"rationale",[本项目研究的背景、理论依据及研究价值，研究现状综述（含参考文献）。],185.79pt,with-bib:true)
  pagebreak(weak:true)
  chunk([三、研究内容（限3000字以内）],"body",[本项目研究目标、研究内容、拟解决的关键问题、创新点。],253.55pt,top:true)
  chunk([四、研究思路（限1000字以内）],"methods",[本项目研究思路（含技术路线）、研究方法。],309.29pt)
  pagebreak(weak:true)
  chunk([五、预期成果（不得出现具体单位名及人名）],"outcomes",[项目的预期成果（包括成果形式、实施范围、受益师生人数等）。],152.6pt,top:true)
  section-title([六、项目实施方案及实施计划（不得出现具体单位名及人名）])
  frame("timeline",[1．研究工作的时间安排及进度、人员分工等。],193.05pt)
  frame("support",[2．完成项目研究的条件和保障措施。],180.19pt)
  v(3pt)
  block(width:W,above:0pt,below:0pt,pad(left:2.2pt,text(size:10.5pt,top-edge:10.5pt)[注：页数不够可增加]))
}
