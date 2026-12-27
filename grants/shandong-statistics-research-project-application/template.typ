#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let b=meta.is_blind
  let a=if b {()} else {meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let aff(x)=x.at("affiliation_list",default:()).map(y=>y.name).join("；")
  let g(k)={let v=meta.at(k,default:"");if v==none {""}else{v}}
  let p(k)=if b {""}else{g(k)}
  let part(s)=s.replace("｜","|").split("|")
  let rows(s)=s.split("\n").filter(x=>x!="").map(part)
  let at(s,i)=s.at(i,default:"")
  let w(s,width)=context {
    for m in (if s==none {""}else{str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let x=m.text
      if x.match(regex("^[!-~]+$"))==none or measure(text(x)).width<=width {text(x)}
      else {let l="";for c in x.clusters(){if l!="" and measure(text(l+c)).width>width {text(l);linebreak();l=c}else{l+=c}};text(l)}
    }
  }
  let h(x)=block(sticky:true,above:0pt,below:13pt,pad(left:13pt,text(font:zh-serif,size:12pt,weight:"bold",x)))
  let td(n,x)=table.cell(colspan:n,x)
  let hc(v,x)=grid(columns:(0pt,1fr),align:horizon,box(height:v),x)
  let br()=pagebreak(weak:true)
  let uni=if p("unit")!="" {p("unit")}else{aff(lead)}
  set document(title:meta.title,author:a.map(who))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:19pt,spacing:19pt)
  set page(paper:"a4",margin:(left:63.5pt,right:63.5pt,top:103pt,bottom:88pt))
  let cover(f)={
    set par(leading:5pt,spacing:5pt)
    pad(left:13.5pt,text(font:zh-sans,size:16pt)[附件 3])
    v(104pt*f)
    align(center,text(font:zh-sans,size:31pt)[山东省统计科研课题申报书])
    v(175pt*f)
    pad(left:48.5pt,right:42pt,{
      set text(font:zh-fangsong,size:16pt)
      for (k,x) in (([课  题  名  称：],meta.title),([课 题 负 责 人：],who(lead)),([所  在  单  位：],uni),([单  位  地  址：],p("address"))){
        grid(columns:(134pt,1fr),align:left+top,k,w(x,238pt));v(13pt*f)
      }
    })
    v(46pt*f);align(center,text(font:zh-sans,size:16pt)[山东省统计科学研究所制表])
    v(9pt*f);align(center,text(size:16pt,if p("date")=="" {[年　 月　 日填]}else{p("date")}))
  }
  context {
    let fit(l:0.0,r:1.0,n:10)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:468pt,cover(q))).height < 626pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  br();h([表 1：基本信息])
  let pr=part(p("profile"))
  table(columns:(84pt,142pt,71pt,171pt),stroke:.66pt,align:center+horizon,inset:4pt,
    hc(23.5pt,[课题名称]),td(3,w(meta.title,373pt)),
    hc(23.5pt,[课题负责人]),w(who(lead),131pt),[职务/职称],w(at(pr,0),161pt),
    hc(23.5pt,[所在单位]),w(uni,131pt),[研究专长],w(at(pr,1),161pt),
    hc(23.5pt,[联系电话]),w(at(pr,2),131pt),[电子邮箱],w(at(pr,3),161pt))
  let team=a.slice(calc.min(1,a.len()));let rr=rows(p("team"))
  let cc=(35.5pt,63pt,182pt,94pt,93.5pt)
  block(width:100%,above:0pt,below:0pt,breakable:team.len()>0,table(columns:cc,stroke:.66pt,inset:4pt,align:center+horizon,
    table.header(repeat:true,td(5,hc(23.5pt,[主要参加人员])),hc(54.5pt,[序号]),[姓名],[单　位],[职务职称],[在本课题研究#linebreak()中承担的任务]),
    ..range(if team.len()==0 {11}else{team.len()}).map(i=>{
      let aa=team.at(i,default:(:));let x=rr.at(i,default:())
      (hc(23.5pt,if team.len()==0 {[]}else{str(i+1)}),w(who(aa),54pt),w(aff(aa),170pt),w(at(x,0),85pt),w(at(x,1),85pt))
    }).flatten(),
  ))
  table(columns:(99pt,182pt,94pt,93pt),stroke:.66pt,align:center+horizon,inset:4pt,
    hc(23.5pt,[预 期 成 果]),w(g("outcome"),171pt),[A 论文],[B 研究报告])
  br()
  let refs=rows(p("recommenders"))
  table(columns:(98pt,74pt,40pt,68pt,59pt,129pt),stroke:.66pt,align:center+horizon,inset:4pt,
    ..([第一推荐人姓名],[第二推荐人姓名]).enumerate().map(((i,label))=>{let z=refs.at(i,default:());(hc(23.5pt,label),w(at(z,0),64pt),[职称],w(at(z,1),58pt),[工作单位],w(at(z,2),119pt))}).flatten())
  v(15pt);h([表 2：课题论证])
  block(width:100%,stroke:.66pt,inset:5pt,breakable:true,above:0pt,below:0pt,context {
    pad(left:10pt,right:12pt,[课题研究目标、主要内容和研究框架、创新点、研究方法等内容，字数不超过4000字。]);parbreak()
    let c={slots.at("body",default:[]);if slots.bibliography not in (none,[]) {render-bib(slots.bibliography)}}
    let z=measure(block(width:458pt,c)).height
    c
    if z < 480pt {v(480pt - z)}
  })
  br()
  pad(left:4.5pt,right:4.5pt,{
    h([表 3：完成项目研究的条件和保证])
    block(width:100%,stroke:.66pt,inset:9pt,breakable:true,above:0pt,below:0pt,context {
      [课题负责人和主要成员已有相关研究成果；完成本课题研究的时间保证，资料设备等科研条件。];parbreak()
      let c=if b {[]}else{slots.at("conditions",default:[])}
      let z=measure(block(width:441pt,c)).height
      c
      if z < 255pt {v(255pt - z)}
    })
    if not b {
      v(15pt);h([表 4：课题负责人所在单位审核意见])
      block(width:100%,stroke:.66pt,inset:9pt,breakable:false,above:0pt,below:0pt,{
        [申请书填写内容是否属实；课题负责人和主要成员是否适合承担申请本课题的研究；能否提供本课题研究所需要的时间、条件。]
        v(123pt);align(right,pad(right:50pt,[单位盖章]));v(30pt);align(right,pad(right:50pt,[年　　 月　　 日]))
      })
    }
  })
}
