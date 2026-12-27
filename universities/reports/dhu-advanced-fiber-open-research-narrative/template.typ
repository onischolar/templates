#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let empty(c)=c in ("",[],[ ],none)
  let blind=val("is_blind")==true
  set document(title:if val("project_title")!="" {val("project_title")} else {val("title")},author:())
  set page(paper:"a4",margin:(left:58.7pt,right:70pt,top:72pt,bottom:72pt),
    background:context {
      let n=counter(page).get().first()
      let x=if calc.rem(n,2)==1 {292.1pt} else {303.4pt}
      place(top+left,dx:x - 15pt,dy:810.8pt,box(width:30pt,align(center,
        text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(n)))))
    })
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:10.05pt,spacing:10.05pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let note=text(fill:rgb("#ff0000"))[#text("--")可加页]
  let fixed-row(c)=box(text(tracking:-.23pt,c))
  let mixed-row(a,b,x)=box(width:100%,height:12pt,baseline:0pt,[
    #place(top+left, text(weight:"bold",a))
    #place(top+left,dx:x,text(tracking:-.42pt,b))
  ])
  let header(h,x,space:21.2pt,top:10.2pt)={v(top);pad(left:x,block(above:0pt,below:0pt,sticky:true,text(weight:"bold",h)));v(space - 12pt)}
  let inner(w,c)=block(width:w,above:0pt,below:0pt,c)
  let frame(x,w,m,c,inc:5.5pt,top:12.7pt,bottom:10pt,flex:false)=context {
    let cw=w - inc - 5.5pt
    let measured=measure(inner(cw,c)).height+top+bottom
    let grows=measure(inner(cw,c)).height+top+bottom > 650pt
    pad(left:x - 58.7pt,right:525.3pt - w - x,block(width:w,
      height:if grows or flex {auto} else {calc.max(m,measured)},
      breakable:grows or flex,above:0pt,below:0pt,stroke:2.25pt,
      inset:(left:inc,right:5.5pt,top:top,bottom:bottom),
      c))
  }
  let line-at(y,c)=place(top+left,dy:y - 12pt,block(width:100%,above:0pt,below:0pt,c))
  let push(s0)=if not empty(s0) {block(above:10.05pt,below:10.05pt,s0)}
  let rtags=(
    (22.05pt,text(weight:"bold")[2、项目的研究内容、研究目标，以及拟解决的关键科学问题（此部分为重点阐述内容）],""),
    (44.10pt,text(weight:"bold")[2.1 研究内容],"research-content"),
    (147.90pt,text(weight:"bold")[2.2 研究目标],"research-goals"),
    (235.35pt,text(weight:"bold")[2.3 拟解决的关键科学问题],"research-questions"),
    (322.80pt,[#mixed-row([3. 拟采取的研究方法和技术路线],[（包括研究工作的总体安排与进度，理论分析计算，实验],166.4pt)#linebreak()#fixed-row([方法与步骤及其可行性分析，可能遇到的问题与解决办法）])],""),
    (366.90pt,text(weight:"bold")[3.1 研究方法和技术路线],"methods"),
    (430.35pt,text(weight:"bold")[3.2 可行性分析],"feasibility"),
    (493.80pt,[#mixed-row([4. 预期成果],[（预期成果与提供形式。如系理论成果，应写明理论上解决哪些问题及其科学],57.5pt)#linebreak()#fixed-row([意义，如系应用性成果或基础性资料，应写明其应用前景）])],"expected-results"),
    (568.05pt,note,""),
  )
  let foundation=(
    (18.75pt,[1、课题相关的工作积累和已取得的研究工作成果],"work-foundation"),
    (192.6pt,[2、其他（主要仪器设备、研究技术人员及协作条件，从其它渠道已得到的经费情况及金额等，希望在本实验室哪个研究组工作也可说明）],"research-conditions"),
    (278.1pt,note,""),
  )
  let grouped(group)={
    let filled=group.any(r=>r.at(2)!="" and not empty(s(r.at(2))))
    if filled {
      for (_,h,k) in group {
        block(above:4pt,below:3pt,sticky:k!="" and not empty(s(k)),h)
        if k!="" {push(s(k))}
      }
    } else {for (y,h,_) in group {line-at(y,h)};v(1pt)}
  }
  let premise=[（研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；或结合国民经济和社会发展中迫切需要解决的关键科技问题来论述其应用前景。附主要参考文献目录）]
  header([一、课题意义与背景],11.4pt)
  frame(55.2pt,469.4pt,319.8pt,{premise;push(s("body"));v(57.75pt);note},top:12.7pt,flex:not empty(s("body")))
  pagebreak(weak:true)
  frame(55.9pt,469.4pt,666pt,
    {if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      block(above:0pt,below:10.05pt,sticky:true)[主要参考文献：]
      render-bib(s("bibliography"))
    } else {line-at(302.75pt,[主要参考文献：]);v(1pt)}},top:12.7pt)
  pagebreak(weak:true)
  header([二、课题工作内容],11.4pt)
  frame(43.9pt,471.3pt,652pt,grouped(rtags),top:0pt)
  pagebreak(weak:true)
  header([三、课题工作基础],.1pt)
  frame(54.6pt,472.5pt,642.5pt,grouped(foundation),top:0pt)
  pagebreak(weak:true)
  header([四、申请者简历],11.4pt,space:10.15pt,top:21pt)
  frame(54.6pt,472.5pt,601.1pt,{
    [#fixed-row([（填写主要学历和研究工作简历；近期发表的与本课题有关的主要论文著作目录及科研成])#linebreak()#fixed-row([果名称，并注明出处；主持或参加的各类科研项目以及所获人才基金项目等，如承担国家、])#linebreak()#fixed-row([科学院、高校的科学基金资助项目，请注明完成情况与国内外评价、引用及应用情况）])]
    if not blind {push(s("research-bio"))}
    v(69pt);note
  },top:8.7pt)
}
