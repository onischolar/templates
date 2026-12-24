#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let fs=latin-serif.slice(0,2)+zh-fangsong
  let front-field(c)=text(font:fs,size:16pt,top-edge:1em,bottom-edge:0pt,stroke:.14pt+black,c)
  let p=5.45pt
  let pitch=5.1pt
  let w=469.7pt
  let mark(t,font:song,size:10.5pt,weight:"regular")=text(t,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
  let at(x,y,t)=place(top+left,dx:x,dy:y,box(t))
  let footer()=context block(width:100%,align(center,move(dx:-4.81pt,box(mark(counter(page).display("1"),size:9pt)))))
  set document(title:if val("title")=="" {[江苏高校哲学社会科学研究项目课题论证活页]}else{val("title")},author:())
  set page(paper:"a4",margin:(left:67.6pt,right:57.98pt,top:76.55pt,bottom:76.55pt),header:none,numbering:none,footer-descent:15.81pt,footer:footer())
  set text(font:song,size:10.5pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:pitch,spacing:pitch,justify:false)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  set heading(numbering:none)
  show heading:set text(font:hei,size:10.5pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:pitch,below:pitch,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context{
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let flip()=pagebreak(weak:true)
  v(36.8pt)
  pad(left:9.05pt,mark("附件 4",font:hei,size:16pt))
  v(23.9pt)
  block(width:100%,above:0pt,below:0pt,align(center,move(dx:-4.7pt,box(mark("江苏高校哲学社会科学研究项目课题论证活页",font:zh-serif,size:22pt,weight:"bold")))))
  v(19.2pt)
  {
    set par(leading:7pt,spacing:7pt)
    let kind=if val("title")=="" and val("discipline")=="" {[重大项目/一般项目（根据申报实际填写）]}else if val("project_type")=="major"{[重大项目]}else if val("project_type")=="general"{[一般项目]}else{[重大项目/一般项目（根据申报实际填写）]}
    pad(left:9.05pt,block(above:0pt,below:0pt,[
      #front-field([项目类别：#kind])\
      #front-field([申报学科：#val("discipline")])\
      #front-field([课题名称：#val("title")])
    ]))
  }
  v(2.9pt)
  let g1=("一、本课题国内外研究现状及趋势，研究本课题的理论和实践价值（限 1500 字，请逐项填写）。",)
  let g2=("二、本课题的研究目标、研究内容、拟突破的重点难点以及创新之处（限 2000 字，请逐项填写）。",)
  let g3=("三、本课题的研究思路、研究方法和研究计划进度（限 1000 字，请逐项填写）。",)
  let g4=("四、本课题预期研究成果及成果的预计去向（预期成果要具体可考核；项目负责人和课题组成员的",
    "成果请分别列出；请严格按照提纲格式逐项填写；此部分主要内容必须与申请书相关内容一致，否",
    "则视为违规申报）。")
  let g5=("五、项目申请人前期相关代表性研究成果；完成本课题研究的条件保障。（限 1000 字，请逐项填",
    "写）。")
  let groups=(
   (g1,33.75pt,496.2pt,(("background","（一）本课题国内外研究现状及趋势",80.55pt),("value","（二）研究本课题的理论和实践价值",127.35pt))),
   (g2,52.85pt,640.1pt,(("objectives","（一）研究目标",99.65pt),("body","（二）研究内容",146.45pt),("challenges","（三）拟突破的重点难点",193.25pt),("innovation","（四）创新之处",240.05pt))),
   (g3,130.85pt,644.5pt,(("approach","（一）研究思路",182.05pt),("methods","（二）研究方法",228.85pt),("schedule","（三）研究计划进度",275.65pt))),
   (g4,193.25pt,640.1pt,(("","（一）本课题组预期中期成果",318.05pt),("interim-lead","1.项目负责人作为独立作者或第一作者所取得的成果",349.25pt),("interim-team","2.课题组成员所取得的成果",396.05pt),("","（二）本课题组预期结项成果",442.85pt),("final-lead","1.项目负责人作为独立作者或第一作者所取得的成果",474.05pt),("final-team","2.课题组成员所取得的成果",520.85pt),("destination","（三）研究成果的预计去向",567.65pt))),
   (g5,349.25pt,640.1pt,(("prior-results","（一）项目申请人前期相关代表性研究成果（限填 5 项）",427.25pt),("support-conditions","（二）完成本课题研究的条件保障",552.05pt))),
  )
  let filled(guide,rows,last:false)=align(left+top,{
        block(sticky:true,above:0pt,below:pitch,mark(guide.join(),font:hei))
        for (k,label,_) in rows {
          block(sticky:true,above:pitch,below:pitch,mark(label))
          if k!="" {s(k)}
        }
        if last and (slots.at("bibliography", default: none) not in (none, [], [ ])) {parbreak();render-bib(s("bibliography"),size:10.5pt,leading:pitch,entry-spacing:pitch)}
      })
  let frame(guide,start,height,rows,last:false)=context {
    let empty=not rows.any(r=>r.first()!="" and measure(block(width:w - 2*p,s(r.first()))).height>.1pt) and (not last or (slots.at("bibliography", default: none) in (none, [], [ ])))
    if empty {
      block(width:w,height:height,stroke:.5pt,above:0pt,below:0pt,breakable:false,{
        for (i,t) in guide.enumerate(){at(p,start + i*31.2pt - 10.5pt,mark(t,font:hei))}
        for (_,label,y) in rows {at(if label.starts-with("（") {p + 5.25pt}else{p},y - 10.5pt,mark(label))}
      })
    }else{
      let prose=filled(guide,rows,last:last)
      let h=measure(block(width:w - 2*p,prose)).height
      block(width:w,stroke:.5pt,above:0pt,below:0pt,breakable:true,{
        pad(x:p,top:p,prose)
        v(calc.max(p,height - p - h))
      })
    }
  }
  let notes(packed:false)={
  v(if packed {15.6pt}else{3.05pt})
  pad(left:9.05pt,block(above:0pt,below:0pt,breakable:false,{
    set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
    set text(tracking:-.12pt)
    let fmark(t)=mark(t,font:fs)
    fmark("说明： 1.项目申请人和社科管理部门应对提交的《论证活页》内容予以严格把关，不得出现负责人信")
    linebreak()
    h(42pt);fmark("息、团队信息和学校背景等其他相关信息，一旦发现直接取消参评资格。")
    linebreak()
    fmark("2. 课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限填 5 项，只填成果")
    linebreak()
    fmark("名称、成果形式（如论文、著作、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、")
    linebreak()
    fmark("单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的")
    linebreak()
    fmark("成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。")
    linebreak()
    fmark("3. 重大项目和一般项目本表总字数分别不得超过 6000 字和 5000 字，须用 A4 纸双面印制，左侧装订，")
    linebreak()
    fmark("不超过 6 个 A4 版面。")
  }))
  }
  context {
    let push=groups.enumerate().any(((i,(guide,_,height,rows)))=>measure(block(width:w - 2*p,filled(guide,rows,last:i==4))).height + 2*p > height)
    if push {
      block(width:w,stroke:.5pt,above:0pt,below:0pt,breakable:true,pad(x:p,y:p,{
        for (n,(guide,_,_,rows)) in groups.enumerate() {
          if n>0 {v(15.6pt)}
          filled(guide,rows,last:n==4)
        }
      }))
      notes(packed:true)
    }else{
      for (n,(guide,start,height,rows)) in groups.enumerate() {
        if n>0 {flip();v(28.6pt,weak:false)}
        let title-extra=if n==0{calc.max(0pt,measure(front-field([课题名称：#val("title")]),width:w - 9.05pt).height - 16pt)}else{0pt}
        frame(guide,start,height - if title-extra>0pt{title-extra+4pt}else{0pt},rows,last:n==4)
      }
      flip()
      v(28.6pt,weak:false)
      block(width:w,height:156.5pt,above:0pt,below:0pt,stroke:.5pt,breakable:false,[])
      notes()
    }
  }
}
