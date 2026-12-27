#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:415.1pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=426.1pt
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:84.6pt,right:84.58pt,top:72pt,bottom:79pt),header:none)
  set text(font:fang,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:415.1pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let info=(("rationale","研究现状与立项意义"),("body","研究目标与研究内容"),("methods","研究思路、研究方法与实施步骤"),("innovation","研究创新"),("outcomes","预期研究成果"),("foundation","前期高教研究成果"),("bibliography","主要参考文献"))
  let filled=info.any(e=>has(e.first())) or refs
  let category=meta.at("project_category",default:"")
  let instructions=[请参照以下方面填写：1.研究现状与立项意义（理论意义与实践意义）；2.研究目标与研究内容；3.研究思路、研究方法与实施步骤；4.研究创新；5.预期研究成果；6.课题负责人在我校工作期间高教研究的成果（3～5项，非高教的不要填写）；7.主要参考文献。总字数以5000字为限。]
  let rubric=[（附专家评审标准：1.选题是否有意义；2.文献分析是否全面、系统；3.研究目标是否明确，研究内容是否完整、系统；4.研究思路是否清晰，研究方法是否适当，研究设计与实施是否规范、可行，论证分析是否严密；5.研究有没有创新；6.预期研究成果是否明确、可及。）]
  let topvalue=if category in ("",none){[]}else{category}
  place(top+left,dx:5.5pt,dy:7.9pt,text(font:hei,size:16pt,top-edge:16pt)[附件3])
  v(55.1pt)
  block(width:100%,above:0pt,below:0pt,align(center,table(columns:(68.4pt,69.2pt,92.8pt,195.2pt),rows:(31.2pt,),stroke:1pt,
    inset:(x:8pt,y:2pt),align:(left+horizon,left+top,left+horizon,left+top),
    [项目编号],[],[申请类别],topvalue)))
  v(43.25pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(font:fang,size:18pt,weight:"bold",top-edge:18pt)[北京信息科技大学高教研究课题设计论证活页]))
  v(12.95pt)
  block(width:100%,above:0pt,below:0pt,pad(left:5.5pt,right:5.5pt,{
    set text(size:16pt,top-edge:16pt)
    set par(leading:5pt,spacing:5pt)
    [#strong[课题名称：]#title]
  }))
  v(5.6pt)
  block(width:W,height:if filled{auto}else{500.9pt},breakable:filled,above:0pt,below:0pt,stroke:1pt,inset:(x:5.5pt,top:11pt,bottom:8pt),{
    block(sticky:filled,above:0pt,below:10pt,{
      set par(leading:19.2pt,spacing:19.2pt,first-line-indent:(amount:21pt,all:true))
      instructions
      parbreak()
      rubric
    })
    if filled {
      for (k,label) in info{
        let present=if k=="bibliography"{refs}else{has(k)}
        if present {
          block(sticky:true,above:8pt,below:6pt,strong(label))
          if k=="bibliography"{render-bib(get("bibliography"),size:12pt,leading:6pt)}
          else{get(k);parbreak()}
        }
      }
    }
  })
  v(11pt)
  block(width:W,above:0pt,below:0pt,inset:(x:5.5pt),breakable:false,{
    set text(size:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    [说明：1.活页上方“项目编号”申请者不填。]
    parbreak()
    pad(left:31.5pt,[
      2.活页文字表述中不得直接或间接透露个人相关背景材料，否则取消参评资格。
      #parbreak()
      3.课题负责人的前期相关成果只填成果名称、成果形式和发表时间，不能填写作者姓名、单位、发表刊物等，非教育教学研究成果不得填写。
      #parbreak()
      4.课题负责人的相关著作、文章不列入参考文献。
    ])
  })
}
