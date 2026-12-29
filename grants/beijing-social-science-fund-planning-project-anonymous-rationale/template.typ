#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:452pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let project=meta.at("project-level",default:"")
  let levels=(major:"重大项目",key:"重点项目",general:"一般项目",youth:"青年项目")
  let level=levels.at(project,default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let name="北京市社会科学基金规划项目论证活页"
  let fields=(("topic","课题说明","课题研究的核心问题（300字以内）"),("rationale","选题依据","与本课题相关的国内外研究动态及相对于已有研究本课题所具有的独特价值（略写）"),("body","研究内容","课题研究的框架思路（要列出提纲或目录）"),("innovation","创新之处","在学术观点、研究方法等方面的特色和创新"),("outcomes","预期成果","本课题研究拟产出的成果及学术价值（略写）"),("bibliography","参考文献","开展本课题研究的主要中外参考文献（略写）"))
  let blank=not refs and not fields.any(e=>has(e.first()))
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let notes=[说明：1.活页文字表述中不得出现任何可能透露申请人身份的信息，否则取消参评资格；2.课题名称要与《申请书》一致，一般不加副标题。]
  set document(title:if title in ("",none){name}else{title},author:())
  set page(paper:"a4",margin:(left:66.3pt,right:66.2pt,top:71.15pt,bottom:70.85pt),header:none,footer:none,
    foreground:pdf.artifact(place(top+left,dy:780.3pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))))
  set text(font:song,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,fill:black)
  set par(leading:4.5pt,spacing:4.5pt,justify:false,first-line-indent:0pt)
  let prose(c)={
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  set table(align:left+top)
  show heading:set block(above:8.5pt,below:4.5pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:452pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{set block(above:gap, below:gap);it}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:46.8pt,above:0pt,below:0pt,pad(top:6.8pt,align(center,text(size:22pt,top-edge:22pt,weight:"bold",tracking:-.856pt,name))))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:3.7pt,bottom:12.05pt),stroke:.5pt,{
    set text(font:kai,size:16pt,top-edge:16pt)
    let form-line(label,val)=block(width:100%,above:0pt,below:0pt,[#label#if val!=none{val}])
    form-line([项目级别：],level)
    v(15.2pt)
    form-line([项目名称：],title)
  })
  let section(i,label)=text(weight:"bold")[#(str(i)+".["+label+"]")]
  let story={
    if blank {
      block(width:100%,height:21.8pt,above:0pt,below:0pt,strong[本表参照以下提纲撰写，内容须与《申请书》表五内容一致（限6000字，含图表内容）。])
      for (i,(_,label,prompt)) in fields.enumerate(){block(width:100%,height:15pt,above:0pt,below:0pt,[#section(i+1,label) #prompt])}
    } else {
      for (i,(k,label,_)) in fields.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:4.5pt,below:4.5pt,sticky:present,section(i+1,label))
        if present{if k=="bibliography"{render-bib(get(k),size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)}else{prose(get(k))}}
      }
    }
  }
  block(width:100%,height:if blank{581.7pt}else{auto},above:0pt,below:0pt,breakable:not blank,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(left:5.5pt,right:5.5pt,top:7.7pt,bottom:7pt),story)
  if blank {pagebreak(weak:true);block(width:100%,height:638.8pt,above:0pt,below:0pt,stroke:.5pt,[])}
  block(width:100%,above:2.9pt,below:0pt,breakable:false,inset:(x:3.9pt),{set text(font:kai);set par(leading:10.5pt,spacing:10.5pt);notes})
}
