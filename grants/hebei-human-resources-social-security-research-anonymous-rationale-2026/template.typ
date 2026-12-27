#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:441pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=460.4pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:67.45pt,right:67.43pt,top:85.05pt,bottom:85.05pt),header:none)
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7.8pt,spacing:7.8pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:441pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let info=(
    ("rationale","1.选题的意义和价值：理论意义、应用价值；省内外同类研究现状述评；本课题的创新程度。"),
    ("body","2.研究内容：研究对象、主要目标、重点难点、框架思路、研究计划及其可行性等。"),
    ("foundation","3.研究基础：课题负责人和主要成员近三年已取得的相关研究成果。"),
    ("support","4.完成课题研究的保障条件：课题组人员的学术背景和人员结构（职务、专业、年龄）；研究时间、资料（主要参考文献，限填20项以内）等条件。"),
    ("outcomes","5.预期成果：成果形式、宣传转化及预期学术价值和社会效益等。"),
  )
  let filled=info.any(e=>has(e.first())) or refs
  let topbox=block(width:454.5pt,table(columns:(81.8pt,141.7pt,87.7pt,143.3pt),rows:(39.3pt,),stroke:.75pt,inset:1pt,align:center+horizon,[课题登记号],[],[课题序号],[]))
  block(width:100%,height:30pt,above:0pt,below:0pt,pad(left:12pt,top:6.2pt,text(font:hei,size:16pt,top-edge:16pt)[附件3]))
  block(width:100%,above:0pt,below:0pt,align(center,topbox))
  block(width:100%,height:57.9pt,above:0pt,below:0pt,inset:(top:19.4pt),align(center,text(font:song,weight:"bold",size:22pt,top-edge:22pt)[河北省人力资源社会保障研究课题论证活页]))
  block(width:W,above:0pt,below:0pt,stroke:1.5pt,inset:(left:5.4pt,right:5.4pt,top:3.95pt,bottom:6.2pt),{
    set text(font:hei,size:15pt,top-edge:15pt)
    set par(leading:5pt,spacing:5pt)
    [课题名称：#if title=="" {text(font:song,size:14pt,weight:"bold",fill:red)[（课题名称与申请书课题名称完全一致）]}else{title}]
  })
  block(width:W,height:if filled{auto}else{491.8pt},above:0pt,below:0pt,breakable:filled,stroke:(left:1.5pt,right:1.5pt,bottom:1.5pt),inset:(left:5.4pt+12.6pt,right:5.4pt+3.55pt,top:5pt,bottom:8pt),{
    block(sticky:true,above:0pt,below:11.2pt,pad(left:-12.6pt,text(font:hei,size:15pt,top-edge:15pt)[课题设计论证]))
    for (k,prompt) in info {
      let present=has(k) or (k=="support" and refs)
      block(above:0pt,below:21.8pt,sticky:present,{set text(size:10.5pt);set par(leading:21.8pt,spacing:21.8pt);prompt})
      if has(k){get(k);parbreak()}
      if k=="support" and refs{
        block(sticky:true,above:4pt,below:4pt,text(weight:"bold")[主要参考文献])
        render-bib(get("bibliography"),size:12pt,leading:7.8pt)
        parbreak()
      }
    }
    block(above:0pt,below:0pt,text(size:10.5pt,[（请按以上五部分逐项填写，限5000字以内，页数不超过6页）]))
  })
  v(4pt)
  block(width:W,breakable:false,above:0pt,below:0pt,inset:(x:12pt),{set par(leading:20.3pt,spacing:20.3pt,first-line-indent:(amount:10.5pt,all:true));[提示：课题设计论证不可出现课题负责人和课题组成员姓名、单位等个人资料，包括正文、页眉页脚、图表等。]})
}
