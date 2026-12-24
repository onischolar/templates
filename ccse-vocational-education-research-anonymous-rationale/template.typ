#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:456pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let name="中国商业经济学会课题设计论证（活页）"
  let fields=(("rationale","选题"),("body","内容"),("innovation","预期价值"),("outcomes","预期成果及实际应用价值、成果去向"),("bibliography","参考文献"))
  let blank=not refs and not fields.any(e=>has(e.first()))
  let song=latin-serif.slice(0,2)+zh-serif
  let fang=latin-serif.slice(0,2)+zh-fangsong
  set document(title:if title in ("",none){name}else{title},author:())
  set page(paper:"a4",margin:(left:59.5pt,right:68.5pt,top:77.7pt,bottom:71pt),header:none,footer:none)
  set text(font:fang,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,fill:black)
  set par(leading:5.5pt,spacing:5.5pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set block(above:5.5pt,below:5.5pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:456pt,it)).height <= 180pt{block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:72.4pt,above:0pt,below:0pt,{
    place(top+left,dx:.7pt,dy:1.5pt,text(font:song,size:16pt,top-edge:16pt,weight:"bold")[附件3])
    place(top+left,dy:29.8pt,block(width:100%,align(center,text(font:song,size:22pt,top-edge:22pt,weight:"bold",name))))
    place(top+left,dy:57.2pt,block(width:100%,align(center,text(size:12pt,top-edge:12pt)[（文件名和课题名称保持一致、文件标题及内容均不能包含个人信息）])))
  })
  let title-box=block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:8.3pt,bottom:9.5pt),stroke:.5pt,{
    set text(size:14pt,top-edge:14pt)
    [课题名称：#if title!=none{title}]
  })
  title-box
  let story={
    if blank{
      [*1.选题：*本课题国内外研究现状述评，选题的意义；*2.内容：*本课题研究的基本思路、主要内容、基本步骤；*3.预期价值：*本课题研究学术观点、学术思想的特色和创新；*4.预期成果及实际应用价值、成果去向；5.参考文献*（课题负责人的成果不列入参考文献，限填10项）。]
    }else{
      for (i,(k,label)) in fields.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:5.5pt,below:5.5pt,sticky:present,strong[#(str(i+1)+". "+label)])
        if present{if k=="bibliography"{render-bib(get(k),size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}else{get(k)}}
      }
    }
  }
  let box-height=calc.min(560.45pt, 693.19pt - 72.4pt - measure(title-box,width:467.28pt).height)
  let short=blank
  block(width:100%,height:if short{box-height}else{auto},above:0pt,below:0pt,breakable:not short,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:4.2pt,bottom:7pt),story)
}
