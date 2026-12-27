#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:14pt)
  let get(k)=slots.at(k,default:[])
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let sans=latin-sans.slice(0,2)+zh-sans
  let title=meta.at("title",default:"")
  let name="学习贯彻党的二十届五中全会精神专项研究"
  let refs=slots.at("bib_entries",default:()).len()>0
  let fields=(("rationale","研究重要性"),("body","主要研究问题"),("methods","研究思路和方法"),("outcomes","预期结论或对策建议"),("basis","研究基础"),("bibliography","参考文献"))
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:493pt,get(k))).height > .1pt
  let blank=not refs and not fields.any(e=>has(e.first()))
  set document(title:if title in (none,""){name+"课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:56.7pt,bottom:if blank{40pt}else{68pt}),header:none,footer:none,
    foreground:place(top+left,dy:801.5pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))
  set text(font:song,lang:"zh",fill:black,size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:493pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{set block(above:gap, below:gap);it}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let top-line(t,h)=block(width:100%,height:h,above:0pt,below:0pt,align(center,text(font:song,size:20pt,top-edge:20pt,weight:"bold",tracking:-.27pt,t)))
  v(8.6pt)
  top-line(name,46.8pt)
  top-line("课题论证活页",38.45pt)
  block(width:100%,above:0pt,below:0pt,sticky:true,{
    set text(font:sans,size:15pt,top-edge:15pt)
    table(columns:(1fr,70.9pt,39.4pt),rows:(55.7pt,),inset:(x:5.5pt,y:6pt),stroke:.5pt,
      table.cell(align:left+horizon,[课题名称：#if title!=none{title}]),
      table.cell(align:left+horizon,inset:(left:5.5pt,right:4pt,y:6pt),[评审编号]),[])
  })
  let core={
    if blank {
      set text(font:song,size:10.5pt,top-edge:10.5pt,weight:"bold")
      let line(x,c)=block(width:100%,height:31.2pt,above:0pt,below:0pt,place(dx:x,block(width:512pt,text(tracking:-.14pt,c))))
      line(21pt,[\* 课题研究的重要性、主要研究问题、基本研究思路和方法、预期结论或对策建议及研究基础（可另附])
      line(0pt,[页），特别是问题的小切口性与成果的转化性。除“研究基础”外，本表与《申报书》表二内容一致，总])
      line(0pt,[字数不超过7000字（以具有80%完成度成果参与申报的，可简单填写本表予以说明，以提交的成果为主参])
      line(0pt,[与评审。提交的成果内不得出现体现作者或研究团队信息的内容）。])
    } else {
      for (k,label) in fields{
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:6pt,below:6pt,sticky:present,text(font:sans,weight:"bold",label))
        if present{if k=="bibliography"{render-bib(get(k),size:14pt,leading:6pt,entry-spacing:6pt)}else{get(k)}}
      }
    }
  }
  block(width:100%,height:if blank{448.3pt}else{auto},above:0pt,below:0pt,breakable:not blank,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(left:5.5pt,right:5.5pt,top:7.2pt,bottom:7pt),core)
  block(width:100%,above:2pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.5pt,top-edge:10.5pt)
    let note(x,c)=block(width:100%,height:20pt,above:0pt,below:0pt,place(dx:x,block(width:465pt,c)))
    note(0pt,[说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。])
    note(35.8pt,[2.课题名称要与《申报书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如])
    note(46.3pt,[论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出]])
    note(46.3pt,[#strong[版社名称、发表时间或刊期等]。申报人承担的已结项或在研项目、与本课题无关的成果等不能作])
    note(46.3pt,[为前期成果填写。申报人的前期成果不列入参考文献。])
    note(35.8pt,[3.为便于评审专家审阅，正文请用四号字并以适当的行距填写，各级标题可用黑体字。])
    note(35.8pt,[4.评审编号不用填写。])
  })
}
