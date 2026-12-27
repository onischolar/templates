#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:493.2pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=504pt
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:72.24pt,bottom:72pt),header:none,footer:context {align(center,move(dy:-11pt,text(font:latin-serif,size:9pt,top-edge:9pt,str(counter(page).get().first()))))})
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:493.2pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let items=(
    ("rationale","选题依据","国内外相关研究的学术史梳理及研究动态；本课题相对已有研究的独到学术价值和应用价值等。"),
    ("body","研究内容","本课题的研究对象、总体框架、重点难点、主要目标等。"),
    ("methods","思路方法","本课题研究的基本思路、具体研究方法、研究计划及其可行性等。"),
    ("innovation","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。"),
    ("research-basis","研究基础","申请人前期相关代表性研究成果、核心观点等。"),
    ("bibliography","参考文献","开展本课题研究的主要中外参考文献。"),
  )
  let filled=items.any(e=>has(e.first())) or refs
  let raw=meta.at("planned_outputs",default:"")
  let data=(if raw==none{""}else{raw}).split("\n").filter(x=>x.match(regex("\\S"))!=none).map(x=>x.replace("｜","|").split("|").map(y=>y.replace(regex("^\\s+|\\s+$"),"")))
  let category=meta.at("project_category",default:"")
  let direction=meta.at("topic_direction",default:"")
  let hei15(body)=text(font:hei,size:15pt,top-edge:15pt,body)
  let mark(on)=box(width:7pt,height:7pt,baseline:1pt,stroke:.65pt,if on{align(center,text(size:7pt,[✓]))}else{[]})
  let select=[#h(15pt)#for k in ("重点课题","一般课题","青年课题"){box(width:133.4pt,[#mark(category==k)#h(4pt)#k])}]
  let code-cell(body,h:31.7pt)=table.cell(colspan:5,align:left+horizon,{
    let H=calc.max(h,measure(block(width:493.2pt,body)).height+6pt)
    block(height:H - 6pt,width:100%,above:0pt,below:0pt,align(left+horizon,body))
  })
  let top=table(columns:(46.55pt,198.45pt,69.45pt,72.3pt,117.25pt),stroke:.5pt,
    inset:(x:5.4pt,y:3pt),align:left+top,
    code-cell(hei15([课题名称：#title])),
    code-cell(hei15([课题类别：#select])),
    code-cell(hei15([选题方向：#if direction in (none,""){[（填对应选题指南的方向）]}else{direction}])),
    table.header(repeat:true,
      table.cell(colspan:5,align:center+horizon,block(height:25.7pt,align(center+horizon,hei15([预期研究成果])))),
      ..([序号],[成果名称],[成果形式],[成果等级],[完成时间]).map(x=>table.cell(align:center+horizon,block(height:22.85pt,align(center+horizon,text(size:10.5pt,weight:"bold",x)))))),
    ..range(calc.max(5,data.len())).map(i=>{
      let row=data.at(i,default:())
      (table.cell(align:center+horizon,block(height:22.85pt,align(center+horizon,if i < data.len(){str(i+1)}else{[]}))),
       ..range(4).map(j=>table.cell(align:left+top,inset:(x:5.4pt,y:4pt),row.at(j,default:""))))
    }).flatten(),
  )
  let pre=[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请书》内容一致，总字数不超过7000字。]
  let box-body(body,h:auto,rule:false)=block(width:W,height:h,breakable:h==auto,above:0pt,below:0pt,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:if rule{.5pt}else{none}),inset:(x:5.4pt,top:8pt,bottom:7pt),body)
  let notes=block(width:W,above:0pt,below:0pt,breakable:false,inset:(left:18.7pt,right:20pt),{
    set text(font:kai,size:10.5pt,top-edge:10.5pt)
    set par(leading:5.1pt,spacing:5.1pt,justify:false)
    [说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。]
    parbreak()
    pad(left:25.6pt)[2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、咨政建议、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研课题、与本课题无关的成果不能作为前期成果填写。申请人的前期成果不列入参考文献。]
  })
  block(width:W,above:0pt,below:0pt,pad(left:44.3pt,move(dy:5.2pt,text(font:hei,size:16pt,top-edge:16pt)[附件3])))
  v(20pt)
  block(width:W,above:0pt,below:0pt,align(center,move(dy:-2.3pt,text(size:18pt,top-edge:18pt,weight:"bold")[高校毕业生就业协会规划课题申报活页])))
  v(8.4pt)
  block(width:W,above:0pt,below:0pt,breakable:true,top)
  let body={
    block(above:0pt,below:18pt,sticky:true,{
      set text(size:10.5pt,weight:"bold",top-edge:10.5pt)
      set par(leading:5.1pt,spacing:5.1pt,first-line-indent:(amount:21pt,all:true))
      pre
    })
    set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt)
    for (i,(key,label,prompt)) in items.enumerate(){
      let hdr=strong(str(i+1)+"."+label+"：")
      if not filled {set par(first-line-indent:0pt,leading:8pt,spacing:8pt);[#hdr#prompt];parbreak()}
      else if (key=="bibliography" and refs) or has(key){
        block(sticky:true,above:8pt,below:8pt,[#h(24pt)#hdr])
        if key=="bibliography"{render-bib(get("bibliography"),size:12pt,leading:8pt)}
        else{get(key);parbreak()}
      }
    }
  }
  let blank=not filled and data.len()<=5
  if blank {
    let ht=measure(block(width:W,top)).height
    box-body(body,h:calc.max(230pt,630.95pt - ht))
    pagebreak(weak:true)
    box-body([],h:591.7pt,rule:true)
  } else{box-body(body)}
  v(4pt)
  notes
}
