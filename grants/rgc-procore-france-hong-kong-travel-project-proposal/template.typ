#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let s(k)=slots.at(k,default:[])
  let team=if blind {()} else {meta.at("authors",default:())}
  let title=meta.at("title",default:"")
  let project-scope=meta.at("project_scope",default:"")
  set document(title:title,author:())
  set page(paper:"a4",margin:(left:66.6pt,right:54.68pt,top:34.2pt,bottom:56.5pt),
    background:context {
      place(top+left,dx:282.65pt,dy:803.2pt,box(width:30pt,align(center,text(font:latin-serif,size:8pt,top-edge:8pt,bottom-edge:0pt,str(counter(page).get().first())))))
      place(top+left,dx:490pt,dy:803.2pt,box(width:68.55pt,align(right,text(font:latin-serif,size:8pt,top-edge:8pt,bottom-edge:0pt,"(Revision 4/26-FT)"))))
    })
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:1.8pt,spacing:1.8pt,justify:false)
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
  let line(it)=block(width:100%,above:0pt,below:0pt,it)
  line(align(right,move(dx:17.95pt,underline(offset:1pt,text(weight:"bold")[Appendix 1]))))
  v(19.75pt)
  line(align(center,move(dx:-5.95pt,text(size:14pt,weight:"bold",top-edge:14pt)[#emph[PROCORE]-FRANCE/HONG KONG JOINT RESEARCH SCHEME])))
  v(18.2pt)
  line(align(center,move(dx:-5.95pt,underline(offset:1pt,text(size:14pt,top-edge:14pt)[Template for Proposal Preparation]))))
  v(15.8pt)
  line(text(size:13pt,top-edge:13pt,par(justify:true,leading:1.95pt,spacing:1.95pt)[This template is provided to facilitate the Hong Kong applicants in preparing their#linebreak(justify:true)
    proposals. Applicants should provide details for subjects addressed in the template as#linebreak(justify:true)
    appropriate. Each proposal should be confined to two A-4 size sheets, i.e. four sides.]))
  v(32.9pt)
  let frame(h,k,min-height,numbered:false)=context {
    let data=s(k)
    let need-extra=((k=="body" and (slots.at("bibliography", default: none) not in (none, [], [ ])))
      or (k=="collaboration" and (team.len() > 0 or project-scope!="" or measure(block(width:471pt,s("deliverables"))).height > .1pt or (not blind and measure(block(width:471pt,s("collaborators"))).height > .1pt)))
      or (k=="title" and title!=""))
    let filled=need-extra or measure(block(width:471pt,data)).height > .1pt
    let contents={
      block(above:0pt,below:1.8pt,sticky:true,h)
      if k=="title" {title}
      else {
        set par(spacing:7.8pt)
        data
      }
      if not filled and numbered {
        for n in ("1.","2.","3…") {block(above:0pt,below:1.8pt,n)}
      }
      if k=="body" and (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}
      if k=="collaboration" {
        if project-scope!="" {block(above:0pt,below:1.8pt,project-scope)}
        if not blind {s("collaborators")}
        for a in team {
          let nm=a.at("name",default:"")
          let units=a.at("affiliation_list",default:()).map(u=>{
            let en=u.at("name_en",default:"")
            if en!="" {en} else {u.at("name",default:"")}
          }).filter(u=>u!="").dedup()
          let task=a.at("project_task",default:"")
          if nm!="" {
            block(above:0pt,below:1.8pt,[
              #text(weight:"bold",nm)#if units.len() > 0 { [ (#(units.join("; ")))] }#if task!="" { [: #task] }
            ])
          }
        }
        s("deliverables")
      }
    }
    let expand=filled and measure(block(width:471pt,contents)).height+3.5pt > min-height
    block(width:474pt,height:if expand {auto} else {min-height},breakable:expand,
      above:0pt,below:0pt,inset:(top:.5pt,bottom:if filled {3pt} else {0pt},x:1.5pt),stroke:.5pt,contents)
  }
  frame([Project Title:],"title",41.9pt)
  v(14.3pt)
  frame([Research Objective(s):],"objectives",55.7pt,numbered:true)
  v(14.3pt)
  frame([Research Plan and Methodology:],"body",83.3pt)
  v(14.3pt)
  frame([Reason(s) for the Choice of the French Collaborator:],"collaborator-choice",55.7pt,numbered:true)
  v(14.3pt)
  frame([Plan for Collaboration#text(size:10.75pt,super("#")):],"collaboration",97.1pt)
  v(3.1pt)
  block(above:0pt,below:0pt,breakable:false,text(size:10pt,top-edge:10pt,
    par(leading:1pt,spacing:1pt,hanging-indent:12.1pt)[#text(size:8.9pt,super("#")) Please indicate the respective role and the specific tasks the Hong Kong and the French collaborators are each responsible for, and the expected deliverables for this project.]))
}
