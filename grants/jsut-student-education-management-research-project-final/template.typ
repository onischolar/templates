#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let b=meta.is_blind
  let a=if b {()}else{meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let g(k)={let x=meta.at(k,default:"");if x==none {""}else{x}}
  let p(k)=if b {""}else{g(k)}
  let u=if p("unit")!="" {p("unit")}else{lead.at("affiliation_list",default:()).map(x=>x.name).join("；")}
  let vlist(s)=s.replace("｜","|").split("|")
  let at(s,i)=s.at(i,default:"")
  let safe(s,w)=context {
    for m in (if s==none {""}else{str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let content=m.text
      if content.match(regex("^[!-~]+$"))==none or measure(text(content)).width<=w {text(content)}
      else {let line="";for c in content.clusters(){if line!="" and measure(text(line+c)).width>w {text(line);linebreak();line=c}else{line+=c}};text(line)}
    }
  }
  let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let td(n,x)=table.cell(colspan:n,x)
  let h(t)=block(sticky:true,above:0pt,below:9pt,text(weight:"bold",t))
  let s(k)=slots.at(k,default:[])
  let section(t,k,min,bib:false)= block(width:100%,inset:5.5pt,stroke:.55pt,above:0pt,below:0pt,breakable:true,{
    h(t)
    context {
      let c={s(k);if bib and (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}}
      let z=measure(block(width:451pt,c)).height
      c
      if z < min {v(min - z)}
    }
  })
  set document(title:meta.title,author:a.map(who))
  set page(paper:"a4",margin:(top:72pt,bottom:69pt,left:84.5pt,right:47.5pt))
  set text(font:zh-sans,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:5pt,spacing:5pt)
  let cover(f)={
    v(74pt*f)
    align(center,pad(right:16pt,text(size:22pt)[江苏理工学院学生教育管理研究课题]))
    v(91pt*f)
    align(center,pad(right:16pt,text(size:26pt,tracking:5pt)[结题报告书]))
    v(244pt*f)
    set text(size:14pt)
    for (label,value) in (([课题名称：],meta.title),([课题负责人：],who(lead)),([所在单位：],u),([日　　 期：],p("cover_date"))){
      grid(columns:(115pt,1fr),align:(center,left),label,safe(value,306pt));v(37pt*f)
    }
  }
  context {
    let fit(l:0.0,r:1.0,n:9)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:463pt,cover(q))).height < 680pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  pagebreak(weak:true)
  let summary=vlist(p("ranks"))
  let profile=vlist(p("profile"))
  {
    set text(size:9pt)
    table(columns:(64pt,62pt,61pt,60pt,56pt,52pt,54pt,54pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,y:2pt),
      hc(24pt,[课题名称]),td(5,safe(meta.title,275pt)),[课题编号],safe(p("project_no"),47pt),
      hc(29pt,[课题负责人]),safe(who(lead),53pt),td(2,{[专业技术职务];if at(profile,0)!=""{linebreak();safe(at(profile,0),108pt)}}),td(2,{[学历];if at(profile,1)!=""{linebreak();safe(at(profile,1),99pt)}}),td(2,{[所在部门];if at(profile,2)!=""{linebreak();safe(at(profile,2),103pt)}}),
      hc(37pt,[实际参加人数]),..([高级],[中级],[初级],[博士],[硕士],[本科],[其他]).enumerate().map(((i,x))=>{x;linebreak();safe(at(summary,i),43pt)}),
    )
  }
  let members=vlist(p("member_titles"))
  table(columns:(76pt,387pt),stroke:.55pt,align:center+horizon,inset:4pt,
    table.header(repeat:true,td(2,hc(25pt,[课题组成员情况（主要成员）])),hc(21pt,[姓 名]),[职 称]),
    ..(if a.len() < 2 {(hc(14pt,[]),[],hc(14pt,[]),[],hc(14pt,[]),[])}else{a.slice(1).enumerate().map(((i,x))=>(hc(22pt,safe(who(x),65pt)),safe(at(members,i),360pt))).flatten()}),
  )
  let f=vlist(p("finance"));let d=vlist(p("dates"))
  table(columns:(76pt,91pt,80pt,70pt,80pt,66pt),stroke:.55pt,align:center+horizon,inset:4pt,
    table.cell(rowspan:2,[课题经费]),hc(23pt,[资助总额]),[#[#safe(at(f,0),53pt)] 千元],table.cell(rowspan:2,[项目期限]),[计划完成日期],safe(at(d,0),54pt),
    hc(23pt,[实际支出金额]),[#[#safe(at(f,1),53pt)] 千元],[实际完成日期],safe(at(d,1),54pt),
  )
  section([一、研究工作总结],"body",503pt)
  section([二、科研研究成果介绍（包含成果主要结论、学术价值及社会效益）],"achievements",321pt)
  section([三、研究成果文件目录],"result_index",91pt,bib:true)
  if not b {
    block(width:100%,stroke:.55pt,inset:5.5pt,above:0pt,below:0pt,breakable:false,{h([专家意见：]);v(81pt);align(right,pad(right:47pt,[专家签名：　　　　 年　月　日]))})
    block(width:100%,stroke:.55pt,inset:5.5pt,above:0pt,below:0pt,breakable:false,{h([学生工作处意见：]);v(92pt);align(right,pad(right:52pt,[盖章 ：　　　　 年　月　日]))})
  }
}
