#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let team=if blind {()} else {meta.at("authors",default:())}
  let title=val("project_title")
  let black=latin-serif.slice(0,2)+zh-sans
  let serif=zh-serif
  set document(title:if title!="" {title} else {val("title")},author:())
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),
    background:context {
      place(top+left,dx:108.05pt,dy:47.5pt,text(font:black,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)[极地环境监测与公共治理教育部重点实验室开放基金资助项目申请书])
      place(top+left,dx:90pt,dy:63.2pt,line(length:415.25pt,stroke:.75pt))
      place(top+left,dx:282.65pt,dy:782.3pt,box(width:30pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first())))))
    })
  set text(font:serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:15.55pt,spacing:15.55pt,first-line-indent:0pt,justify:true)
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
  let plan=(
    ([项目的立项依据。],[（研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；或结合国民经济和社会发展中迫切需要解决的关键科技问题来论述其应用前景。附主要参考文献目录）],"body",23.85pt),
    ([项目的研究内容、研究目标,以及拟解决的关键科学问题。],[（此部分为重点阐述内容）],"objectives",165pt),
    ([拟采取的研究方案及可行性分析。],[（包括有关方法、技术路线、实验手段、关键技术等说明）],"research-plan",252.5pt),
    ([本项目的特色与创新之处。],[],"innovation",356.35pt),
    ([年度研究计划及预期研究结果。],[（包括拟组织的重要学术交流活动、国际合作与交流计划等）],"timeline",416.3pt),
  )
  let foundation=(
    ([工作基础],[（与本项目相关的研究工作积累和已取得的研究工作成绩）],"foundation",23.85pt),
    ([工作条件],[（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用本重点实验室等研究基地的计划与落实情况）],"facilities",81.3pt),
    ([申请人简介],[（包括申请人和项目组主要参与者的学历和研究工作简历，近期已发表与本项目有关的主要论著目录和获得学术奖励情况及在本项目中承担的任务。论著目录要求详细列出所有作者、论著题目、期刊名或出版社名、年、卷（期）、起止页码等；奖励情况也须详细列出全部受奖人员、奖励名称等级、授奖年等）],"bios",168.8pt),
    ([承担及完成的科研项目情况],[（申请人和项目组主要参与者正在承担和已经完成的科研项目情况，要注明项目的名称和编号、经费来源、起止年月、与本项目的关系及负责的内容等）],"project-records",339pt),
  )
  let has(s)=s not in ("",[],none,[ ])
  let real(k,i,a,key)={
    let v=val("participant"+str(i)+"_"+k)
    if has(v) {v} else {a.at(key,default:"")}
  }
  let person(a,i)={
    let nm=a.at("name",default:"")
    let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let role=real("task",i,a,"project_task")
    let bio=real("bio",i,a,"research_bio")
    if has(nm) {
      block(above:0pt,below:5pt,sticky:has(bio),[
        #text(weight:"bold",nm)#if units.len()>0 { [（#(units.join("；"))）] }#if has(role) { [：#role] }
      ])
      if has(bio) {block(above:0pt,below:8pt,bio)}
    }
  }
  let micro-gap=h(.85pt)
  let column-head(i,h,p,second)={
    set par(leading:15.55pt,spacing:15.55pt,first-line-indent:0pt,justify:false)
    if second {
      par(hanging-indent:7.1pt)[#text(font:latin-serif,str(i+1)+")")#micro-gap#text(weight:"bold",h)#p]
    } else {
      par[#text(font:latin-serif,str(i+1)+")")#micro-gap#text(weight:"bold",h)#p]
    }
  }
  let frame(title0,seq,w,x,second:false)={
    v(8.75pt)
    block(width:100%,above:0pt,below:0pt,sticky:true,text(font:if second {zh-fangsong} else {serif},size:14pt,top-edge:14pt,bottom-edge:0pt,title0))
    v(7.95pt)
    context {
      let a=if second {6.6pt} else {5.4pt}
      let cw=w - a - 5.4pt
      let populated=seq.any(r=>has(s(r.at(2)))) or (second and team.len()>0) or (not second and (slots.at("bibliography", default: none) not in (none, [], [ ])))
      let content={
        if populated {
          v(5.85pt)
          for (i,(h,p,k,_)) in seq.enumerate() {
            block(width:100%,above:0pt,below:8pt,sticky:true,column-head(i,h,p,second))
            if not (blind and k in ("bios","project-records")) {
              if k=="bios" {
                for (j,a) in team.enumerate() {person(a,j+1)}
              }
              if has(s(k)) {s(k)}
            }
            if i==0 and not second and (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}
            if i < seq.len() - 1 {v(15pt)}
          }
        } else {
          for (i,(h,p,_,y)) in seq.enumerate() {
            place(top+left,dx:0pt,dy:y - 12pt - 6pt,block(width:cw,above:0pt,below:0pt,column-head(i,h,p,second)))
          }
        }
      }
      let grows=populated and measure(block(width:cw,content)).height+14pt > 660.85pt
      pad(left:x,right:415.3pt - w - x,block(width:w,height:if grows {auto} else {660.85pt},breakable:grows,above:0pt,below:0pt,stroke:.5pt,
        inset:(left:a,right:5.4pt,top:6pt,bottom:8pt),content))
    }
  }
  frame([立项依据与研究内容],plan,426.8pt,-1.5pt)
  pagebreak(weak:true)
  frame([研究基础与工作条件],foundation,424.55pt,.7pt,second:true)
}
