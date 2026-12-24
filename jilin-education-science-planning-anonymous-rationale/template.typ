#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let value(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let title=value("title")
  let name="吉林省教育科学规划课题论证活页"
  set document(title:if title in ("",none){name}else{title},author:())
  set page(paper:"a4",margin:(left:65.5pt,right:75.9pt,top:57pt,bottom:74.7pt),header:none,
    background:context place(top+left,dy:802.6pt,block(width:595.28pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:12pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context { show figure.caption:cap=>block(sticky:true,breakable:false,cap); if it.placement==none and measure(block(width:420pt,it)).height <= 190pt {block(breakable:false,it)} else {it} }
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let B(body,height:auto,above:0pt,below:0pt,sticky:false)=block(width:100%,height:height,above:above,below:below,sticky:sticky,body)
  let expert-head(words)=text(size:14pt,weight:"bold",words)
  let expert-detail(words)={
    set text(size:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    words
  }
  B(pad(left:5.5pt,top:4pt,[附件3：]),height:30pt)
  B(pad(left:77.5pt,top:4pt,text(size:18pt,weight:"bold")[吉林省教育科学规划课题评审意见表]),height:68pt)
  pad(left:5.4pt,table(columns:(62.1pt,35.4pt,229.8pt,60.4pt,61.4pt),
    rows:(62.9pt,62.9pt,62.9pt,62.9pt,34.6pt,34.8pt,38.8pt),
    stroke:.5pt,inset:(x:5pt,y:0pt),align:center+horizon,
    ..([评价指#linebreak()标],[比#linebreak()重],[指标说明],[分值选#linebreak()择],[专家评#linebreak()分]).map(expert-head),
    [选题],[30],table.cell(align:left+horizon,expert-detail([主要考察选题的学术价值或应用价值；对国内外研究现状的总体把握程度。])),[0-30],[],
    [论证],[50],table.cell(align:left+horizon,expert-detail([主要考察研究内容、基本观点、研究思路、研究方法、创新之处。])),[0-50],[],
    [研究基础],[20],table.cell(align:left+horizon,expert-detail([主要考察研究积累，以及研究成果与课题的相关度。])),[0-20],[],
    table.cell(colspan:2,expert-head([综合评价])),[],expert-head([总得分]),[],
    table.cell(colspan:2,expert-head([备注])),table.cell(colspan:3,[]),
    table.cell(colspan:5,align:left+horizon,expert-head([评审专家（签章）：]))))
  B(pad(left:10pt,top:3pt,{
    set text(font:kai,size:10.5pt)
    set par(leading:5.1pt,spacing:5.1pt)
    [说明：1.本表由评审专家填写，申请人不得填写。项目登记号不填。]
    linebreak()
    h(31.5pt)
    [2.“备注”栏可简要填写需要说明的其他事项或不填写。]
    linebreak()
    h(31.5pt)
    [3.本表须评审专家本人签字或盖章有效。]
  }),height:73pt)
  B(pad(left:95.5pt,top:4pt,text(size:18pt,weight:"bold",name)),height:36.5pt,sticky:true)
  let prompts=(
    ("rationale","选题依据",[国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独到学术价值和应用价值等。]),
    ("body","研究内容",[本课题研究的主要目标、主要内容（辅以框架说明）、重点难点等。]),
    ("methods","思路方法",[本课题研究的基本思路、具体研究方法、研究计划及其可行性等。]),
    ("innovation","创新之处",[在学术思想、学术观点、研究方法等方面的特色和创新。]),
    ("outcomes","预期成果",[成果形式及预期转化应用情况。]),
    ("bibliography","参考文献",[开展本课题研究的主要中外参考文献。]),
  )
  let has(k)=if k=="bibliography"{slots.bibliography not in (none,[],[ ])}else{get(k) not in ([],none) and measure(block(width:420pt,get(k))).height>.1pt}
  let filled=prompts.any(a=>has(a.first()))
  pad(left:5.4pt,right:-5.4pt,block(width:100%,breakable:true,stroke:.5pt,inset:(bottom:if filled{7pt}else{0pt}),above:0pt,below:0pt,{
    B(pad(left:5.5pt,right:6pt,top:7pt,bottom:10pt,{
      set text(font:hei,size:15pt)
      set par(leading:5pt,spacing:5pt)
      [课题名称：#title]
    }),height:auto,sticky:true)
    line(length:100%,stroke:.5pt)
    v(8pt)
    B(pad(left:5.5pt,right:3pt,{
      set par(leading:20.7pt,spacing:20.7pt)
      par(first-line-indent:(amount:21pt,all:true),
      text(size:10.5pt,weight:"bold",tracking:-.42pt,[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容详实，排版清晰。总字数不#linebreak()超过5000字。需附主要参考文献目录。]))}),below:20pt)
    pad(left:26.5pt,right:0pt,{
      for (i,(k,l,p)) in prompts.enumerate(){
        if filled {
          B(text(weight:"bold",str(i+1)+"."+l+"："),below:8pt,sticky:has(k))
          if k=="bibliography"{render-bib(get(k),size:12pt,leading:8pt)}else{get(k)}
          if has(k){v(8pt)}
        } else {
          if i==0 {
            set text(tracking:-.19pt)
            [#text(weight:"bold")[1.选题依据：]国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的#linebreak()独到学术价值和应用价值等。]
          } else {
            [#text(weight:"bold",str(i+1)+"."+l+"：")#p]
          }
          if i + 1 < prompts.len(){parbreak()}
        }
      }
      if not filled {v(88.5pt)}
    })
  }))
  v(36.8pt)
  B(pad(left:10.7pt,align(center,text(size:16pt,weight:"bold")[研究基础])),below:5.6pt,sticky:true)
  let hdr(body)=table.cell(align:center+horizon,body)
  let native(title,heads,cols,keys,heights,hhead)={
    set text(font:song,size:10.5pt)
    set par(leading:5.1pt,spacing:5.1pt,justify:false)
    let head=(
      table.cell(colspan:cols.len(),align:left+horizon,block(above:0pt,below:0pt,height:33pt,pad(left:20pt,top:10pt,title))),
      hdr(box(height:hhead,align(center+horizon,heads.first()))),
      ..heads.slice(1).map(hdr)
    )
    let rows=range(1,6).map(i=>{
      let k=keys.first()+str(i)+"_"
      (table.cell(align:center+horizon,box(height:heights.at(i - 1),align(center+horizon,str(i)))),..keys.slice(1).map(col=>{
        let val=value(k+col)
        table.cell(align:if col in ("rank","role","date","kind"){center+horizon}else{left+top},val)
      }))
    }).flatten()
    table(columns:cols,stroke:.5pt,inset:(x:4pt,y:0pt),..head,..rows)
  }
  native([1.申请人及团队成员近5年取得的与本课题相关的主要科研成果（限填5项以内）。],
    ([序号],[成果名称],[成果形式],[发表期刊（或出版机构、使用单位）及时间],[成果级别（期刊级别、出版社级别等）],[本人#linebreak()排序]),
    (36.2pt,160.9pt,67.4pt,72pt,82.9pt,34.1pt),("output","title","kind","venue","tier","rank"),
    (36.9pt,38.5pt,40.7pt,42.7pt,41.3pt),125.3pt)
  native([2.申请人及团队成员近5年承担或参与的与本课题相关的主要科研课题（限填5项以内）。],
    ([序号],[课题名称],[立项单位],[本人角色],[起止时间]),
    (36.2pt,160.9pt,67.4pt,72pt,117pt),("project","title","agency","role","date"),
    (48.6pt,48.6pt,48.6pt,48.6pt,45.4pt),44.4pt)
  B(pad(left:5.5pt,top:1pt,{
    set text(font:kai,size:10.5pt)
    set par(leading:5.1pt,spacing:5.1pt)
    grid(columns:(31.5pt,1fr),align:left+top,[说明：],[
      1.活页文字表述中不得直接或间接透露申请人及团队的个人信息或相关背景资料，否则取消参评资格。

      2.活页内容与《申报书》第二部分【课题论证】、第三部分【研究基础】所填内容需一致。
    ])
  }))
}
