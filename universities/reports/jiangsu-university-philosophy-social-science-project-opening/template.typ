#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show: oni-academic-defaults
  show std.heading: set text(size:14pt)
  let blind=meta.is_blind
  let get(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let pv(k)=if blind {""} else {get(k)}
  let team=if blind {()} else {meta.authors}
  let lead=team.at(0,default:(:))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let department=if pv("department")=="" {aff(lead)} else {pv("department")}
  let coll="发展规划与科技部（新时代职业教育研究中心）"
  let actual=if pv("attendees")=="" {team.map(a=>a.name).filter(n=>n.match(regex("[A-Za-z0-9㐀-鿿]"))!=none).join("、")} else {pv("attendees")}
  let event=pv("event").replace("｜","|").split("|")
  let br()=pagebreak(weak:true)
  let lc(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  set document(title:meta.title,author:team.map(a=>a.name))
  set text(font:zh-kai,lang:"zh",size:14pt,overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt)
  set page(paper:"a4",margin:(left:89.8pt,right:58.5pt,top:72.3pt,bottom:65pt),footer:context {
    if counter(page).get().first()>1 {pad(right:31.3pt,align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1"))))}
  })
  let w(s,width)=context {
    for y in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=y.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)}
      else {let a="";for c in t.clusters(){if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c}else{a+=c}};text(a)}
    }
  }
  let cv(f)={
    place(top+left,dx:-18.9pt,dy:-17.4pt,line(stroke:.75pt,length:453.4pt))
    v(74.7pt*f)
    move(dx:-15.65pt,align(center,{
      box(text(size:36pt,weight:"bold")[江苏高校哲学社会科学研究]);v(39pt*f);box(text(size:36pt,weight:"bold")[项目开题报告])
    }))
    v(115pt*f)
    pad(left:9.7pt,table(columns:(153pt,251pt),inset:5pt,stroke:.6pt,align:center+horizon,
      ..(([项 目 名 称],meta.title),([项 目 类 别],get("type_name")),([项 目 编 号],pv("code")),([项目主持人],lead.at("name",default:"")),([项目所属部门],department),([计划起止时间],get("range")),([填 报 日 期],pv("date"))).map(((l,s))=>(lc(26.5pt,l),w(s,239pt))).flatten()))
    v(89pt*f)
    pad(right:31.3pt,align(center,text(size:16pt)[#coll 制#linebreak()2026 年 10 月]))
  }
  context {
    let safety=calc.max(0pt,measure(block(width:238pt,text(meta.title))).height - 23pt)+calc.max(0pt,measure(block(width:238pt,text(department))).height - 23pt)
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:447pt,cv(f))).height < 695pt - calc.min(safety,100pt) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br();v(7pt)
  block(width:399.2pt,above:0pt,below:0pt,{
    set text(weight:"bold");set par(leading:12pt,spacing:12pt)
    [开题活动提示：];linebreak();[　　开题主要研讨课题研究的具体方案，根据课题立项时专家给出的评审意见，进一步研讨课题的目标、内容、方法和研究过程，并听取开题评议专家的意见，进一步修正课题研究方案。]
  })
  v(20pt)
  let pane(width,min,inside,sign:[],after:0pt,indent:146pt)={
    block(width:width,stroke:.6pt,inset:(left:6pt,right:6pt,top:4pt,bottom:6pt),above:0pt,below:0pt,breakable:true,context {
      inside
      let used=measure(block(width:width - 12pt,inside)).height
      if used < min {v(min - used)}
      if sign!=[] {
        block(width:100%,above:0pt,below:0pt,breakable:false,{
          pad(left:indent,sign)
        })
        if used < min {v(after)}
      }
    })
  }
  let intro={
    [*一、开题活动简况：*开题时间、地点、主持人、评议专家、参与者。]
    if not blind {
      for (label,x) in (([开题时间：],event.at(0,default:"")),([地点：],event.at(1,default:"")),([主持人：],event.at(2,default:"")),([评议专家：],pv("experts")),([参与者：],actual)) {
        if x!="" {parbreak();label;w(x,385pt)}
      }
    }
  }
  pane(399.2pt,566pt,intro)
  br()
  let report={
    [*二、开题报告要点：*研究现状、目标、内容、方法、过程、分工、预期成果等，要求具体明确、可操作，限1000字。]
    parbreak()
    slots.at("body",default:[])
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
  }
  pane(414.7pt,535pt,report,sign:if blind {[]} else {[#text(font:zh-serif)[课题负责人签名：]#linebreak()#v(20pt)　　　年　月　日]},after:54pt,indent:226pt)
  if not blind {
    br();pane(416.2pt,535pt,[*三、专家评议要点：*侧重于对课题组汇报要点逐项进行可行性评估，并提出意见和建议，限600字。],sign:[评议专家组签名：#linebreak()#v(60pt)　　　年　月　日],after:27pt,indent:146pt)
    br();pane(415.7pt,669pt,{[*四、重要变更：*侧重说明对照申请材料，根据课题立项评审专家意见，和开题时评议专家的意见所作的研究计划调整，限300字。];parbreak();slots.at("changes",default:[])})
    br()
    pane(415.7pt,199pt,[*五、所属部门意见*],sign:[负责人签名：#linebreak()#v(20pt)　　　年　月　日],after:13pt,indent:212pt)
    v(16pt)
    pane(447pt,261pt,[*六、#coll 意见*],sign:[负责人签名：#linebreak()#v(20pt)　　　年　月　日],after:27pt,indent:226pt)
  }
}
