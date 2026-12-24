#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=465.2pt
  let title=meta.at("title",default:"")
  let s(k)=slots.at(k,default:[])
  let rows=(
    ("选题依据","国内外相关研究的学术史梳理及研究动态；本项目相对于已有研究的独到学术价值和应用价值等。","rationale"),
    ("研究内容","本项目的研究对象、总体框架、重点难点、主要目标等。","body"),
    ("思路方法","本项目研究的基本思路、具体研究方法、研究计划及其可行性等。","methods"),
    ("创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。","innovation"),
    ("预期成果","成果形式、使用去向及预期社会效益等。","outcomes"),
    ("研究基础","项目负责人前期相关研究成果、核心观点等。","research-basis"),
    ("参考文献","开展本项目研究的主要中外参考文献。","bibliography"),
  )
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let present(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))} else {s(k) not in ([],none) and measure(block(width:W - 11pt,s(k))).height>0.1pt}
  let filled=rows.any(r=>present(r.last()))
  set document(title:if title==none or title=="" {"福州市社会科学规划项目论证活页"} else {title},author:())
  set page(paper:"a4",margin:(left:66.6pt,right:63.5pt,top:72.3pt,bottom:72.2pt),header:none,footer-descent:18pt,
    footer:context pad(right:20.8pt,align(center,move(dy:-6.3pt,text(font:latin-serif,size:9pt,counter(page).display("1"))))))
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set text(font:hei,size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none {block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let frame(c,h:auto,in-y:0pt)=block(width:W,height:h,inset:(x:5.5pt,top:in-y,bottom:if h==auto{8pt}else{0pt}),stroke:.5pt,above:0pt,below:0pt,breakable:h==auto,c)
  let lead=[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，突出重点，排版清晰，总字数不超过 2000 字。以“研究内容”“思路方法”为重点。“参考文献”限 10 条，以核心文献为主。]
  let notes={
    set text(font:zh-fangsong,size:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    parbreak()
    [2.项目名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本项目无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。]
    parbreak()
    [3.请用 A4 纸双面打印，左侧装订。]
  }
  place(top+left,dy:14pt,block(width:W,above:0pt,below:0pt,pad(right:20.8pt,align(center,text(font:hei,size:22pt)[福州市社会科学规划项目论证活页]))))
  v(87pt)
  block(above:0pt,below:0pt,inset:(left:5.5pt),text(font:hei,size:16pt,[#underline(stroke:.8pt)[项目名称：]#if title!=none{title}]))
  v(6.2pt)
  if not filled {
    place(top+left,dy:109.2pt,frame({
      place(top+left,dy:26pt,block(width:W - 11pt,above:0pt,below:0pt,{
        set text(size:10.5pt,weight:"bold");set par(first-line-indent:0pt,leading:20.7pt,spacing:20.7pt);h(21pt);lead
      }))
      place(top+left,dy:91pt,block(width:W - 11pt,above:0pt,below:0pt,{
        set text(size:10.5pt);set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt)
        for (idx,(t,d,_)) in rows.enumerate(){h(16.7pt);[#(idx+1). #strong("["+t+"]")　#d];parbreak()}
      }))
      place(top+left,dx:21pt,dy:442pt,text(font:zh-fangsong,size:13pt,weight:"bold")[（正文请用 11–12 号宋体、行距 20 磅排版，各级标题请用黑体字）])
    },h:588.2pt))
    pagebreak()
    frame([],h:47.3pt)
    v(10pt);pad(left:5.5pt,right:26pt,notes)
  } else {
    frame({
      for (idx,(label,_,k)) in rows.enumerate() {
        if present(k) {
          heading([#(idx+1)．[#label]],level:1,numbering:none,outlined:false)
          if k=="bibliography" {render-bib(s(k),size:12pt,leading:8pt)}
          else {set par(first-line-indent:(amount:24pt,all:true));s(k)}
        }
      }
    },in-y:8pt)
    v(10pt);block(breakable:false,pad(left:5.5pt,right:26pt,notes))
  }
}
