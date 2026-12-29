#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:455pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let raw=meta.at("project-level",default:"")
  let level=(major:"重大项目",key:"重点项目").at(raw,default:"重大项目/重点项目")
  let number=meta.at("guide-number",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let name="北京市习近平新时代中国特色社会主义思想研究中心项目论证活页"
  let fields=(("rationale","选题说明"),("body","研究内容"),("methods","思路方法"),("innovation","创新之处"),("publication-plan","宣传阐释任务完成计划"),("outcomes","预期成果"),("survey-plan","调研计划"),("bibliography","参考文献"),("basis","研究基础"))
  let blank=not refs and not fields.any(e=>has(e.first()))
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let sans=latin-sans.slice(0,2)+zh-sans
  set document(title:if title in (none,""){name}else{title},author:())
  set page(paper:"a4",margin:(left:81pt,right:48.4pt,top:71.05pt,bottom:70.8pt),header:none,footer:none,
    foreground:pdf.artifact(place(top+left,dy:775.3pt,block(width:210mm,context align(center,h(32.6pt)+text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,counter(page).display("1")))))))
  set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set text(size:12pt,font:sans,weight:"bold")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:455pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let front(t,h)=block(width:100%,height:h,above:0pt,below:0pt,align(center,text(font:kai,size:12pt,top-edge:12pt,t)))
  v(7pt)
  front("北京市习近平新时代中国特色社会主义思想",32pt)
  front("研究中心项目论证活页",25.25pt)
  let form(t,bottom:11.2pt)=block(width:100%,above:0pt,below:0pt,sticky:true,stroke:(left:.75pt,right:.75pt,bottom:.5pt),inset:(left:5.5pt,right:5.5pt,top:8pt,bottom:bottom),text(font:sans,t))
  block(width:100%,height:0pt,above:0pt,below:0pt,place(left,line(length:100%,stroke:.75pt)))
  form([项目名称：#if title!=none{title}],bottom:11.55pt)
  form([项目级别：#level])
  form([选题依据：选自《课题指南》第#if number in (none,""){h(20pt)}else{number}题（题目不得修改）])
  let head(i,label)=text(font:sans,weight:"bold")[#(str(i)+".["+label+"]")]
  let core={
    if blank {
      set text(size:10.5pt,top-edge:10.5pt)
      let guide(dx,c)=block(width:100%,height:20pt,above:0pt,below:0pt,place(dx:dx,block(width:475pt,c)))
      guide(21pt,text(font:sans)[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰，除添加“研])
      guide(0pt,text(font:sans)[究基础”的内容外，本表内容须与《项目申请书》“项目设计论证”内容一致（重大项目限10000字、])
      guide(0pt,text(font:sans)[重点项目限7000字）。])
      guide(21pt,[#head(1,"选题说明")  简要说明申请课题所要研究和解决的问题。除必要的学术史梳理或综述外，应着重])
      guide(0pt,[阐明本课题设计相对于已有研究的独到学术价值、应用价值和社会意义。])
      guide(21pt,[#head(2,"研究内容")  本项目的研究对象、总体框架（须列出二级提纲）、重点难点、主要目标等。])
      guide(21pt,[#head(3,"思路方法")  本项目研究的基本思路、具体研究方法、研究计划及其可行性等。])
      guide(21pt,[#head(4,"创新之处")  在学术思想、学术观点、研究方法等方面的特色和创新。])
      guide(21pt,[#head(5,"宣传阐释任务完成计划")  在中央“三报一刊”、学术类核心期刊等报刊媒体发表论文的题目、])
      guide(0pt,[内容及时间安排。])
      guide(21pt,[#head(6,"预期成果")  阶段性成果和最终成果的成果形式、使用去向、成果转化方向等。])
      guide(21pt,[#head(7,"调研计划")  项目研究过程中计划开展的各类调研等。])
      guide(21pt,[#head(8,"参考文献")  开展本项目研究的主要中外参考文献。])
      guide(21pt,[#head(9,"研究基础")  项目申请人在中央主要媒体或学术期刊发表文章情况、核心观点及社会评价等。主])
      guide(0pt,[要列举近5年作为第一作者发表/独著/主编与课题研究主题相关的代表性研究成果，限10篇/部以])
      guide(0pt,[内。])
    } else {
      for (i,(k,label)) in fields.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:6pt,below:6pt,sticky:present,pad(left:21pt,head(i+1,label)))
        if present{if k=="bibliography"{render-bib(get(k),size:12pt,leading:6pt,entry-spacing:6pt)}else{get(k)}}
      }
    }
  }
  block(width:100%,height:if blank{527.3pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    stroke:(left:.75pt,right:.75pt,bottom:if blank{.25pt}else{.5pt}),inset:(left:5.5pt,right:5.5pt,top:1.9pt,bottom:7pt),core)
  if blank{pagebreak(weak:true);block(width:100%,height:568.6pt,above:0pt,below:0pt,stroke:(left:.75pt,right:.75pt,top:.25pt,bottom:.5pt),[])}
  block(width:100%,above:2.1pt,below:0pt,breakable:false,{
    set text(font:kai,size:12pt,top-edge:12pt)
    let n(dx,c)=block(width:100%,height:21pt,above:0pt,below:0pt,place(dx:dx,block(width:500pt,text(tracking:if dx==7pt{-.12pt}else{0pt},c))))
    n(31pt,[说明：1.活页内容不得直接或间接透露个人信息或相关背景资料，否则取消参评资格；])
    n(7pt,[2.项目名称要与《项目申请书》一致；3.请用小四号宋体、1.5倍行距排版，各级标题用黑体字])
    n(7pt,[除提示说明外重大项目不超过15个A4版面，重点项目不超过10个A4版面。])
  })
}
