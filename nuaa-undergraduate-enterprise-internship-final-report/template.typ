#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let n=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let paper=(paper:"a4",margin:70.85pt,header:none,footer:none)
  let t(x,size:12pt,b:false)=text(x,font:sf,size:size,weight:if b{"bold"}else{"regular"})
  let title(x,size:14pt)=block(width:100%,sticky:true,above:8pt,below:12pt,t(x,size:size,b:true))
  let label(x)=block(width:100%,sticky:true,above:6pt,below:9pt,t(x,b:true))
  let band(h)=block(width:100%,sticky:true,fill:rgb("e0e0e0"),stroke:.6pt,inset:6pt,align(left,t(h,b:true)))
  let item(h,k,min)=table(columns:(1fr,),align:left+top,stroke:.6pt,inset:0pt,
    table.cell(fill:rgb("e0e0e0"),inset:6pt,t(h,b:true)),
    table.cell(inset:7pt,if has(k){s(k)}else{v(min)}))

  let field(x)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),t(x,size:14pt))
  let member(i,k)=g("member_"+str(i)+"_"+k)
  let member-id(i)=safe("member_"+str(i)+"_student_id")
  let tagged=n.enumerate().map(((i,x))=>if i>=5 or member-id(i+1)==""{x}else{[#x（#member-id(i+1)）]})
  set document(title:meta.title,author:n)
  set page(..paper)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:2em,all:true),justify:true)
  page(..paper,{
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
    v(130pt);align(center,image("official-emblem.png",width:113pt))
    v(35pt);align(center,t([“企业项目式”实习结题报告],size:22pt,b:true))
    v(76pt)
    align(center,block(width:338pt,grid(columns:(112pt,1fr),row-gutter:8pt,align:left+bottom,
      t([项 目 编 号：],size:14pt),field(g("project_id")),
      t([项 目 名 称：],size:14pt),field(meta.title),
      t([项目所属学院：],size:14pt),field(g("school")),
      t([学生团队成员：],size:14pt),field(tagged.join([／])),
      t([校内指导教师：],size:14pt),field(safe("school_supervisor")),
      t([实 习 单 位：],size:14pt),field(safe("host")),
      t([企业指导教师：],size:14pt),field(safe("host_supervisor")),
      t([填 报 日 期：],size:14pt),field(align(center,if g("date")==""{[20　 年　月　日]}else{g("date")})))))
    v(1fr);align(center,t([南京航空航天大学　教务部],size:14pt))
  })
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    label(q+h.body)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  title([一、项目概况])
  item([1. 项目总体情况],"overview",147pt)
  band([2. 学生团队成员])
  table(columns:(.5fr,1.3fr,1.2fr,1fr,1fr,1fr),inset:(x:4pt,y:8pt),align:center+horizon,stroke:.6pt,
    table.header([序号],[学生姓名],[学号],[专业],[班级],[工作量占比]),
    ..range(1,6).map(i=>(
      str(i),n.at(i - 1,default:""),member-id(i),member(i,"major"),safe("member_"+str(i)+"_class"),
      if member(i,"share")==""{[]}else{[#member(i,"share")%]}
    )).flatten())
  title([二、项目实施情况])
  item([1. 解决的企业实际问题],"problem",100pt)
  item([2. 技术方案],"body",105pt)
  item([3. 结论与成果],"results",118pt)
  if has("innovation") or has("evaluation"){
    title([三、项目创新与应用评价]);item([1. 创新点],"innovation",100pt);item([2. 应用情况及企业评价],"evaluation",105pt)
  }
  if has("reflection") or has("future"){
    title([四、总结与展望]);item([1. 实习收获与体会],"reflection",127pt);item([2. 实习项目展望],"future",96pt)
  }
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:7pt,entry-spacing:7pt)
  }
  if has("appendix"){title([五、成果附件]);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
