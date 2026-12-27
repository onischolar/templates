#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let official-lines = (((12.84pt,11.54pt,"Please describe the framework and significance of the international joint research incorporating the following"),
  (2.88pt,12.24pt,"points. You may switch the order of items and/or the order of descriptions in each item if necessary."),
  (2.88pt,12.96pt,"・The level of advancement and future potential of the proposed research domain or field."),
  (2.88pt,12.24pt,"・Prospects of the project having a global impact and making a scientific contribution to the research domain or"),
  (11.4pt,12.24pt,"field."),
  (2.88pt,12.96pt,"・Necessity and importance for the project to have large-scale and long-term support."),
  (2.88pt,12.24pt,"・Concrete description of the participating researchers and their roles within the whole group, made up of the Japan-"),
  (11.4pt,11.52pt,"side research team comprising the applicants and postdocs and/or doctoral students, and the overseas research"),
  (11.4pt,12.24pt,"team."),
  (2.88pt,12.96pt,"・The applicants’ achievements and/or experience in international collaboration."),
  (2.88pt,12.24pt,"・The superiority of the group of applicants, in particular the research capacity of the international joint"),
  (11.4pt,12.24pt,"researcher(s), and the significance of doing the proposed research via international collaboration."),
  (2.88pt,14.26pt,"・The state of preparation toward implementing the international joint research plan.")),
((12.84pt,11.54pt,"Please describe the contents of the research plan incorporating the following points. You may switch the order"),
  (2.88pt,12.24pt,"of items and/or the order of descriptions in each item if necessary."),
  (2.88pt,12.24pt,"・Background of the proposed research including the circumstances leading to this research proposal, global"),
  (11.4pt,11.52pt,"research trends related to the proposed research, and the positioning of the research within the relevant domain"),
  (11.4pt,12.24pt,"or field."),
  (2.88pt,12.96pt,"・Research objectives and methodologies."),
  (2.88pt,12.24pt,"・”Key research questions or issues” at the core of the research plan, and the originality and creativity of the"),
  (11.4pt,12.24pt,"research."),
  (2.88pt,12.24pt,"・Details of the applicants’ ability to conduct the research, the research environment, and the state of preparation"),
  (12.84pt,13.54pt,"toward implementing the research project.")),
((2.88pt,11.54pt,"Please concretely and clearly describe the plan for fostering early-career researchers incorporating the following"),
  (2.88pt,12.24pt,"points."),
  (2.88pt,12.24pt,"・A concrete plan for fostering early-career researchers, including dispatch of those researchers to overseas"),
  (11.4pt,11.52pt,"research institutions and international exchange (names of overseas research institutions, significance and"),
  (11.4pt,11.52pt,"necessity of dispatch to these institutions, dispatch period, future prospects after returning, etc.). List the names"),
  (11.4pt,11.52pt,"of the participating postdocs and doctoral students of the Japan-side team, up to about the second fiscal year of"),
  (11.4pt,11.52pt,"the project if they have already been specified. The status of coordination of the plan with overseas counterpart"),
  (11.4pt,12.24pt,"teams should also be clarified."),
  (2.88pt,12.12pt,"・The roles and positions of early-career researchers in conducting the research project, and details of measures to"),
  (11.4pt,12.24pt,"be taken to support their self-reliance."),
  (2.88pt,14.38pt,"・Other unique ideas and initiatives.")))
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()}else{meta.at("authors",default:())}
  set document(title:meta.at("title",default:""),author:())
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt)
  set par(leading:2.75pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show std.heading: set text(size:11pt)
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let titles=("Framework and Significance of International Joint Research (no more than 5 pages)","Research Plan (no more than 5 pages)","Plan for Fostering Early-career Researchers (no more than 4 pages)")
  let keys=("framework","body","early-career")
  let heights=(164.18pt,125.30pt,135.38pt)
  let fixed-box(i)=block(width:100%,height:heights.at(i),stroke:1.44pt,above:0pt,below:0pt,inset:(top:.35pt,bottom:0pt,x:0pt),{
    for (x,h,t) in official-lines.at(i){
      context {
        let txt=text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,t)
        let w=measure(box(txt)).width+1pt
        let maxw=463.52pt - x - 2.6pt
        block(height:h,above:0pt,below:0pt,pad(left:x,scale(x:if w>maxw {maxw / w*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:w,txt))))
      }
    }
  })
  for i in range(3) {
    set page(paper:"a4",margin:(left:70.94pt,right:70.94pt,top:56.7pt,bottom:56.7pt),
      background:place(top+left,dx:70.94pt,dy:25.9pt,
        block(width:453.46pt,align(right,text(font:latin-serif,size:12pt,weight:"bold",top-edge:12pt,[International Leading Research S-64(2)-#(i+1)])))))
    block(width:100%,above:0pt,below:0pt,height:14.46pt,move(dy:-2pt,text(font:latin-serif,size:12pt,weight:"bold",top-edge:12pt,titles.at(i))))
    pad(left:-5.04pt,right:-5.04pt,fixed-box(i))
    v(7pt)
    s(keys.at(i))
    if i==0 {
      for a in authors {
        let n=a.at("name",default:"")
        let org=a.at("affiliation_list",default:()).map(v=>v.at("name_en",default:v.at("name",default:""))).filter(v=>v!="").dedup().join("; ")
        let task=a.at("project_task",default:"")
        par([#text(weight:"bold",n)#if org not in (none,"",[],[ ]) { [ (#org)] }#if task not in (none,"",[],[ ]) { [: #task] }])
      }
      if not blind {s("collaborators")}
    }
    if i==1 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:6pt,render-bib(s("bibliography")))}
    if i < 2 {pagebreak(weak:true)}
  }
}
