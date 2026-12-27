#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()}else{meta.at("authors",default:())}
  let lead=authors.at(0,default:(:))
  let val(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],())
  let nm(a)=a.at("name",default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).dedup().join("；")
  let tx(n,c,font:zh-sans)=text(font:font,size:n,top-edge:n,bottom-edge:0pt,c)
  let category=if val("project")=="youth"{"青年基金项目"}else{"规划基金项目"}
  let rule(v)=block(width:100%,stroke:(bottom:.55pt),inset:(y:4pt),{set par(leading:4pt,spacing:4pt);tx(16pt,if has(v){v}else{[ ]})})
  let field(k,v,shaded:true)=block(above:0pt,below:0pt,fill:if shaded{rgb("#dedede")}else{none},inset:(y:2pt),grid(columns:(113pt,239pt),align:left+horizon,tx(16pt,k),rule(v)))
  let frame(t,x)=block(width:100%,breakable:true,stroke:.6pt,above:13pt,below:0pt,{
    block(width:100%,sticky:true,stroke:(bottom:.45pt),inset:(x:6pt,y:5pt),tx(10.5pt,t))
    pad(x:6pt,top:5pt,bottom:8pt,{
      set par(first-line-indent:(amount:21pt,all:true))
      show heading:set par(first-line-indent:0pt)
      show table.cell:set par(first-line-indent:0pt)
      show figure.caption:set par(first-line-indent:0pt)
      x
    })
  })
  set document(title:meta.title,author:authors.map(nm))
  set text(font:zh-sans,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,justify:true,first-line-indent:(amount:21pt,all:true))
  set heading(numbering:"1.1")
  show std.heading: set text(size:10.5pt)
  show heading:set block(sticky:true,above:9pt,below:9pt)
  show figure:set block(above:19.5pt,below:19.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(stroke:.55pt,inset:(x:4pt,y:5pt))
  set footnote(numbering:"1")
  if not blind {
    {
      set page(paper:"a4",margin:(left:133.5pt,right:109.4pt,top:108.7pt,bottom:162.9pt))
      set par(first-line-indent:0pt,justify:false,spacing:0pt)
      move(dx:-12.05pt,align(center,tx(24pt,[教育部人文社会科学研究项目])))
      v(76.5pt)
      move(dx:-12.05pt,align(center,tx(26pt,[申 请 评 审 书])))
      v(72pt)
      field([项 目 类 别：],category)
      field([受 理 范 围：],val("discipline_range"))
      field([课 题 名 称：],meta.title)
      field([项目负责人：],nm(lead))
      field([学 校 代 码：],val("school_code"))
      field([所 在 学 校：],if has(val("school")){val("school")}else{unit(lead)})
      field([申 请 日 期：],val("fill_date"),shaded:false)
      v(1fr)
      move(dx:-12.05pt,align(center,tx(16pt,[教 育 部 社 会 科 学 司 制])))
    }
    {
      set page(paper:"a4",margin:(left:64.3pt,right:72.1pt,top:72pt,bottom:69pt),footer-descent:26%,footer:align(center,tx(9pt,context counter(page).display("1"),font:latin-serif)))
      counter(page).update(1)
      set par(first-line-indent:0pt)
      table(columns:(108pt,1fr),align:left+horizon,[申请人信息],[姓名：#nm(lead) #h(1em) 工作单位：#unit(lead)],[主要研究成果],table.cell(align:left+top,s("applicant-research")))
      let members=authors.slice(calc.min(1,authors.len()))
      if members.len()>0{
        table(columns:(74pt,1fr,91pt,82pt),
          table.header([姓名],[工作单位],[分工情况],[签名]),
          ..members.enumerate().map(((i,a))=>(nm(a),unit(a),val("member_tasks").split("；").at(i,default:""),[])).flatten())
      }
      if has(s("team-research")){frame([课题组成员近三年来与本课题有关的主要研究成果],s("team-research"))}
    }
  }
  {
    set page(paper:"a4",margin:(left:61.5pt,right:74.8pt,top:72pt,bottom:69pt),footer-descent:26%,footer:align(center,tx(9pt,context counter(page).display("1"),font:latin-serif)))
    if blind {counter(page).update(1)}
    set par(first-line-indent:0pt)
    block(above:0pt,below:9pt,tx(10.5pt,[B 表（自此往下不得出现申请人个人身份信息，否则申请书作废！）]))
    table(columns:(108pt,1fr),fill:(x,y)=>if x==0 {rgb("#dedede")}else{none},
      [重点研究方向],val("direction"),[受理范围],val("discipline_range"),[课题名称],meta.title,[学科及代码],val("subject_code"),
      [研究类别],val("research_type"),[计划完成时间],val("end_date"),[最终成果形式],val("result_type"),[申请经费总额（万元）],val("requested_funding"))
    frame([一、本课题研究的理论和实际应用价值，目前国内外研究的现状和趋势（限 2 页，不能加页）],s("context"))
    frame([二、本课题的研究目标、研究内容、拟突破的重点和难点（限 2 页，不能加页）],slots.body)
    frame([三、本课题的研究思路和研究方法、计划进度、前期研究基础及资料准备情况（限 2 页，不能加页）],s("methods-plan"))
    frame([四、本课题研究的中期成果、最终成果，研究成果的预计去向（不得加页）],s("results"))
    if has(s("bibliography")){render-bib(s("bibliography"))}
  }
}
