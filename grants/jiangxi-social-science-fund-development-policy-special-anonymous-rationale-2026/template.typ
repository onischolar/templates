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
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:56.95pt,bottom:55pt),header:none,footer:context {align(center,move(dy:1pt,text(font:latin-serif,size:9pt,top-edge:9pt,str(counter(page).get().first()))))})
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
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
    ("topic-statement","选题说明","选题所研究的具体问题、研究视角和核心概念（300字以内）。"),
    ("rationale","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是国家社科基金同类项目的独到学术价值和应用价值。"),
    ("body","研究内容","课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）"),
    ("innovation","创新之处","在学术观点、研究方法等方面的特色和创新。"),
    ("outcomes","预期成果","成果形式、宣传转化及预期学术价值和社会效益等。（略写）"),
    ("bibliography","参考文献","开展本课题研究的主要中外参考文献。（略写）"),
  )
  let filled=items.any(e=>has(e.first())) or refs
  let discipline=meta.at("discipline",default:"")
  let dv=if discipline in (none,""){[]}else{discipline}
  let code-box(label,value,a,b,align-label:center)={
    set text(size:10.5pt,top-edge:10.5pt)
    let h=calc.max(31.2pt,measure(block(width:b - 9pt,value)).height+6pt)
    table(columns:(a,b),rows:(h,),stroke:1pt,align:(align-label+horizon,left+horizon),inset:(x:4.5pt,y:3pt),label,value)
  }
  v(15.65pt)
  block(width:W,above:0pt,below:0pt,pad(left:63pt,grid(columns:(167.4pt,54pt,156.6pt),align:top,
    code-box([学科分类],dv,77.4pt,90pt),[],code-box([项目序号],[],54pt,102.6pt,align-label:left),
  )))
  v(61.6pt)
  block(width:W,above:0pt,below:0pt,align(center,text(size:18pt,top-edge:18pt,weight:"bold")[江西省社会科学基金项目课题论证活页]))
  v(13.95pt)
  let title-row={
    set text(font:hei,size:15pt,top-edge:15pt)
    set par(leading:8pt,spacing:8pt)
    [课题名称：#title]
  }
  let title-height=calc.max(31.7pt,measure(block(width:493.2pt,title-row)).height+10pt)
  block(width:W,height:title-height,above:0pt,below:0pt,sticky:true,stroke:.5pt,inset:(x:5.4pt),align(left+horizon,title-row))
  let guide1=[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排]
  let guide2=[版规范。本表与《申请书》表二内容一致，总字数不超过7000字。]
  let narrative={
    let lh(i,lab)=strong(str(i+1)+". ["+lab+"]")
    if not filled {
      let first(i)=if i==1 {"国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是国"} else if i==2 {"课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思"} else{items.at(i).at(2)}
      let cont(i)=if i==1 {"家社科基金同类项目的独到学术价值和应用价值。"}else{"路要列出提纲或目录）"}
      let line(body,x,h)=block(width:100%,height:h,above:0pt,below:0pt,pad(left:x,body))
      line(text(size:10.5pt,top-edge:10.5pt,weight:"bold",guide1),21pt,31.2pt)
      line(text(size:10.5pt,top-edge:10.5pt,weight:"bold",guide2),0pt,26.5pt)
      for (i,(_,lab,_)) in items.enumerate(){
        line([#lh(i,lab) #h(5pt)#first(i)],19pt,20pt)
        if i in (1,2){line(cont(i),98.4pt,20pt)}
      }
    } else {
      set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt)
      for (i,(key,label,_)) in items.enumerate(){
        if (key=="bibliography" and refs) or has(key){
          block(sticky:true,above:8pt,below:8pt,[#h(19pt)#lh(i,label)])
          if key=="bibliography"{render-bib(get("bibliography"),size:12pt,leading:8pt)}
          else{get(key);parbreak()}
        }
      }
    }
  }
  block(width:W,height:if filled{auto}else{550.7pt},breakable:filled,above:0pt,below:0pt,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:none),inset:(x:5.4pt,top:if filled{8pt}else{20.3pt},bottom:8pt),narrative)
  if not filled{
    pagebreak(weak:true)
    block(width:W,height:691.7pt,above:0pt,below:0pt,stroke:.5pt)
  }
  v(11.1pt)
  block(width:W,above:0pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.5pt,top-edge:10.5pt)
    set par(leading:9.5pt,spacing:9.5pt,justify:false)
    [说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。]
    parbreak()
    pad(left:35.8pt)[2.课题名称要与《申请书》一致，一般不加副标题。]
  })
}
