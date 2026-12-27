#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:441pt,get(k))).height > .1pt
  let refs=slots.at("bib_entries",default:()).len()>0
  let title=meta.at("title",default:"")
  let raw=meta.at("project-kind",default:"general")
  let kind=if raw in ("key","general","youth","later","popular"){raw}else{"general"}
  let kind-label=(key:"重点项目",general:"一般项目",youth:"青年项目",later:"后期资助项目",popular:"科普项目").at(kind)
  let regular=(("rationale","选题依据","本课题研究的意义和价值。（略写）"),("body","研究内容","本课题的总体框架、主要观点、详细提纲。"),("methods","研究方法","本课题的具体研究方法及其可行性。"),("outcomes","预期成果及效益","成果形式和效益概述。"),("basis","研究基础","前期相关代表性研究成果及社会评价。（略写）"),("bibliography","参考文献","开展本课题研究的主要参考文献。（略写）"))
  let popular=(("rationale","选题依据","项目的选题重要性和宣传普及价值等。（略写）"),("body","项目内容","若开展系列活动请逐项列出。"),("implementation","实施计划","包括时间、地点、实施主体、受众主体、项目规模、预期效果，以及项目实施保障条件，体现具体措施及其可行性。"),("outcomes","预期成果及效益","成果形式和效益概述。"),("basis","工作基础","前期已有成果。"))
  let late=(("rationale","选题说明"),("body","主要内容"),("views","主要观点"),("methods","研究方法"),("value","学术价值"),("issues","问题与改进"),("unfinished","未完成章节"),("implementation","研究计划"),("prior-funding","已获资助"))
  let keys=("rationale","body","methods","outcomes","basis","implementation","views","value","issues","unfinished","prior-funding","bibliography")
  let blank=not keys.any(k=>has(k)) and not refs
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let sans=latin-sans.slice(0,2)+zh-sans
  let rules=[#text(font:sans)[说明：] #linebreak()
    1.本项目论证活页单独装订，不要夹在申报书中。 #linebreak()
    2.活页文字表述中不得直接或间接透露个人信息或相关背景资料。 #linebreak()
    3.课题名称要与《申报书》一致。前期相关代表性研究成果限填10项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申报人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申报人的前期成果不列入参考文献。]
  set document(title:if title in (none,""){"宜宾市社科基金项目设计论证活页"}else{title},author:())
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:71.6pt,right:71.4pt),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:8pt,spacing:8pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:441pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,above:0pt,below:0pt,height:28pt,pad(left:18.5pt,top:2pt,text(font:sans,size:16pt,top-edge:16pt)[附件3]))
  block(width:100%,above:0pt,below:0pt,height:39pt,align(center,text(size:22pt,top-edge:22pt,tracking:-1pt,weight:"bold")[2026年度宜宾市社科基金项目设计论证活页]))
  block(width:100%,above:0pt,below:0pt,height:77.35pt,align(center,text(font:kai,size:16pt,top-edge:16pt,tracking:-1pt)[（#if blank and title in (none,"") and meta.at("project-kind",default:none)==none {h(25pt);[此处填写项目类别];h(25pt)}else{kind-label}）]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(left:5.5pt,right:5.5pt,top:3.2pt,bottom:12.25pt),stroke:.5pt,text(font:sans,size:15pt,top-edge:15pt)[课题名称：#if title!=none{title}])
  let head(i,label)=text(weight:"bold")[#(str(i)+".["+label+"]")]
  let prompt(i,label,msg)=par(first-line-indent:(amount:21pt,all:true))[#head(i,label) #msg]
  let copy = {
    if blank {
      par(first-line-indent:(amount:21pt,all:true),strong[重点项目、一般项目、青年项目参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。（3000字左右）])
      for (i,(_,label,msg)) in regular.enumerate(){prompt(i+1,label,msg)}
      v(18pt)
      par(first-line-indent:(amount:21pt,all:true))[#strong[后期资助项目]填写本成果选题说明（选题所研究的具体问题、研究视角和核心概念），主要内容，主要观点，研究方法，学术价值；存在问题和需要改进之处，未完成章节情况；下一步研究计划；特别注明已获资助情况。（3000字左右）]
      v(18.8pt)
      par(first-line-indent:(amount:21pt,all:true),strong[科普项目参照以下提纲撰写：（3000字左右）])
      for (i,(_,label,msg)) in popular.enumerate(){prompt(i+1,label,msg)}
    } else {
      let fields=if kind=="later"{late}else{(if kind=="popular"{popular}else{regular}).map(row=>row.slice(0,2))}
      for (i,(k,label)) in fields.enumerate() {
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:8pt,below:8pt,sticky:present,pad(left:21pt,head(i+1,label)))
        if present {if k=="bibliography" {render-bib(get(k),size:12pt,leading:8pt,entry-spacing:8pt)}else{get(k)}}
      }
    }
  }
  block(width:100%,height:if blank{517.3pt}else{auto},above:0pt,below:0pt,breakable:not blank,inset:(left:5.5pt,right:5.5pt,top:1.2pt,bottom:7pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),copy)
  if blank {
    pagebreak(weak:true)
    block(width:100%,height:314.35pt,above:0pt,below:0pt,stroke:.5pt,[])
  }
  block(width:100%,above:5pt,below:0pt,inset:(left:18.5pt,right:18.3pt),breakable:false,{set par(leading:4pt,spacing:4pt,justify:false);set text(font:kai);pad(left:21pt,rules)})
}
