#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:437pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let level=(major:"重大项目",key:"重点项目",general:"一般项目").at(meta.at("project-level",default:""),default:"")
  let select=meta.at("selection-mode",default:"")
  let topic=meta.at("special-topic",default:"")
  let number=meta.at("guide-number",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let name="北京市社会科学基金决策咨询项目论证活页"
  let fields=(("topic","课题说明","课题研究的核心问题（300字以内）。"),("rationale","选题依据","与本课题相关的研究动态及北京市实际工作进展实施情况。"),("body","研究内容","本课题研究的基本思路、主要内容（可附框架提纲）及重点难点。"),("survey","调研计划","到相关实际工作部门开展调研的计划安排。"),("outcomes","预期成果","本课题研究拟产出的决策咨询研究报告及在重要报刊发表的理论文章。"),("bibliography","参考资料","开展本课题研究的主要数据、资料、文献。"))
  let blank=not refs and not fields.any(e=>has(e.first())) and not has("sources")
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:if title in ("",none){name}else{title},author:())
  set page(paper:"a4",margin:(left:91pt,right:56.3pt,top:72.3pt,bottom:73.2pt),header:none,footer:none,
    foreground:pdf.artifact(place(top+left,dx:91pt,dy:781pt,block(width:448pt,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))))
  set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
  let prose(c)={
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  set table(align:left+top)
  show heading:set block(above:10.0pt,below:6pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:437pt,it)).height <= 180pt{block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:46.8pt,above:0pt,below:0pt,pad(top:7.5pt,align(center,text(size:22pt,top-edge:22pt,weight:"bold",name))))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:5pt,bottom:11.9pt),stroke:.5pt,{
    set text(font:kai,size:16pt,top-edge:16pt,weight:"bold")
    block(width:100%,above:0pt,below:0pt,[项目级别：#if level!=""{level}else{[ #h(14.5pt)#text(font:song,size:10.5pt,weight:"regular")[（请务必填写重大项目、重点项目、一般项目之一）]]}])
    v(14pt)
    block(width:100%,above:0pt,below:0pt,[项目名称：#if title!=none{title}])
  })
  let section(i,label)=text(weight:"bold")[#(str(i)+".["+label+"]")]
  let story={
    if blank{
      set text(size:10.5pt,top-edge:10.5pt)
      set par(leading:9.5pt,spacing:9.5pt)
      block(width:100%,height:40pt,above:0pt,below:0pt,[#h(21pt)#strong[本表参照以下提纲撰写，须与《申请书》表六内容一致（重大项目限6000字，其他类别项目限3000字）。]])
      for (i,(_,label,prompt)) in fields.enumerate(){
        block(width:100%,height:20pt,above:0pt,below:0pt,[#h(21pt)#section(i+1,label) #prompt])
      }
    }else{
      for (i,(k,label,_)) in fields.enumerate(){
        let present=if k=="bibliography"{refs or has(k) or has("sources")}else{has(k)}
        block(width:100%,above:6pt,below:6pt,sticky:present,section(i+1,label))
        if present{
          if k=="bibliography"{
            if has("sources"){get("sources")}
            if refs or has(k){render-bib(get(k),size:12pt,leading:6pt,entry-spacing:6pt)}
          }else{prose(get(k))}
        }
      }
    }
  }
  block(width:100%,height:if blank{585.9pt}else{auto},above:0pt,below:0pt,breakable:not blank,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:3.6pt,bottom:7pt),story)
  if blank{pagebreak(weak:true);block(width:100%,height:577.7pt,above:0pt,below:0pt,stroke:.5pt,[])}
  block(width:100%,above:0pt,below:0pt,breakable:false,{
    block(width:100%,above:0pt,below:0pt,inset:(x:5.5pt,top:8.8pt,bottom:12.5pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),{
      set text(font:hei,tracking:-.26pt)
      if blank or select not in ("guide","self"){
        [选题依据：1.依据《课题指南》专题#h(6pt)第#h(6pt)题设计；2.依据《课题指南》专题#h(6pt)自选设计]
      }else if select=="guide"{
        [选题依据：1.依据《课题指南》专题 #topic 第 #number 题设计]
      }else{
        [选题依据：2.依据《课题指南》专题 #topic 自选设计]
      }
    })
    block(width:100%,above:2.2pt,below:0pt,{
      set text(font:kai,size:9pt,top-edge:9pt)
      set par(leading:6pt,spacing:6pt)
      [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。2.课题名称要与《申请书》一致，一般不加副标题。3.重大项目为8个A4版面，其他类别项目为4个A4版面。正文请用小四号宋体字和合适行距排版，各级标题可用黑体字。]
    })
  })
}
