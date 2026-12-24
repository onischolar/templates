#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let get(k)=slots.at(k,default:[])
  let t=meta.at("title",default:"")
  let title=if t==none{""}else{t}
  let W=459pt
  let ink=rgb("#333333")
  set document(title:if title==""{"自治区文化和旅游调研课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:72pt,right:64.28pt,top:72.5pt,bottom:73.5pt),header:none,
    background:context place(top+left,dy:781.4pt,
      block(width:595.28pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))
  set text(font:song,size:10.5pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:10.5pt)
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:448pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let B(body,height:auto,above:0pt,below:0pt,sticky:false)=block(width:100%,height:height,above:above,below:below,sticky:sticky,body)
  let code(a,b,label)=table(columns:(a,b),rows:(32.2pt,),stroke:.75pt,inset:0pt,align:center+horizon,label,[])
  pad(left:2.5pt,grid(columns:(142.8pt,144pt,159.5pt),align:top,
    code(54.3pt,88.5pt,[登记号]),[],code(54pt,105.5pt,[项目编号])))
  v(45.3pt)
  B(pad(right:7.4pt,align(center,text(size:22pt,weight:"bold",fill:ink)[2026年度自治区文化和旅游调研课题])),height:46.8pt)
  B(pad(right:7.4pt,align(center,text(size:22pt,weight:"bold",fill:ink)[论证活页])),height:35.5pt)
  let name=text(font:hei,size:16pt,weight:"bold",fill:ink,[课题名称：#title])
  let nh=calc.max(29.4pt,measure(block(width:426pt,name)).height + 4pt)
  B(pad(left:25.9pt,right:4pt,top:4pt,name),height:nh,sticky:true)
  let headings=(
    ("rationale","选题依据",[国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独到学术价值和应用价值等。]),
    ("body","研究内容",[本课题的研究对象、总体框架、重点难点、主要目标等。]),
    ("methods","思路方法",[本课题研究的基本思路、具体研究方法、研究计划及其可行性等。]),
    ("innovation","创新之处",[在学术思想、学术观点、研究方法等方面的特色和创新。]),
    ("outcomes","预期成果",[成果形式、使用去向及预期社会效益等。]),
    ("foundation","研究基础",[课题负责人前期相关研究成果、核心观点等。]),
    ("bibliography","参考文献",[开展本课题研究的主要中外参考文献。]),
  )
  let has(k)=if k=="bibliography"{slots.bibliography not in (none,[])}
    else{get(k) not in ([],none) and measure(block(width:448pt,get(k))).height > .1pt}
  let filled=headings.any(a=>has(a.first()))
  block(width:W,height:if filled{auto}else{443.6pt},above:0pt,below:0pt,breakable:filled,stroke:.5pt,
    inset:(x:5.5pt,top:11.4pt,bottom:if filled{7pt}else{0pt}),{
      B({
        set par(leading:20.7pt,spacing:20.7pt)
        par(first-line-indent:(amount:21pt,all:true),text(weight:"bold",
          [本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过7000字。]))
      },below:16.7pt)
      for (i,(k,label,hint)) in headings.enumerate(){
        let n=str(i+1)+(if i < 2{". "}else{"．"})
        let bold=text(font:song,weight:"bold",[\[#label\]])
        if filled {
          B([#n#bold],above:2.5pt,below:5.5pt,sticky:has(k))
          if k=="bibliography"{render-bib(get(k),size:10.5pt,leading:5.5pt)}else{get(k)}
        } else {
          pad(left:16.7pt,[#n#bold #hint])
          if i + 1 < headings.len(){v(5.5pt)}
        }
      }
    })
  let notes-1=[活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
  let notes-2=[课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、]
  let notes-2b=[成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。]
  let notes-3=[本表须用A3纸双面印制中缝装订，正文请用合适字号行距排版，各级标题可用黑体字，项目登记号和项目序号不填。]
  v(11.4pt)
  {
    set text(font:kai,fill:ink)
    set par(leading:20.7pt,spacing:20.7pt)
    if filled {
      B(pad(left:18.1pt,[说明：1. #notes-1]),below:8pt)
      B(pad(left:33.8pt,[2. #notes-2#notes-2b]),below:8pt)
      B(pad(left:33.8pt,[3. #notes-3]))
    } else {
      B(pad(left:18.1pt,[说明：1. #notes-1]),below:20.7pt)
      B(pad(left:44.3pt,[2. #notes-2]))
      pagebreak(weak:true)
      v(10.5pt)
      B(pad(left:33.8pt,right:21.7pt,notes-2b),below:20.7pt)
      B(pad(left:33.8pt,right:21.7pt,[3. #notes-3]))
    }
  }
}
